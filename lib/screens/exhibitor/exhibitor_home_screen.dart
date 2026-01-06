import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'browse_page.dart';
import 'my_application_page.dart';
import 'colors.dart';
import '../auth/login_screen.dart'; // ✅ ADD THIS ONLY

class ExhibitorHomePage extends StatefulWidget {
  const ExhibitorHomePage({super.key});

  @override
  State<ExhibitorHomePage> createState() => _ExhibitorHomePageState();
}

class _ExhibitorHomePageState extends State<ExhibitorHomePage> {
  String exhibitorName = 'Exhibitor';

  int total = 0;
  int pending = 0;
  int approved = 0;
  int rejected = 0;

  @override
  void initState() {
    super.initState();
    fetchUserName();
  }

  /// =========================
  /// FETCH USER NAME (SAFE)
  /// =========================
  Future<void> fetchUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;

    if (doc.exists) {
      setState(() {
        exhibitorName = doc.data()?['name'] ?? 'Exhibitor';
      });
    }
  }

  /// =========================
  /// APPLICATION STATS STREAM (SAFE)
  /// =========================
  Stream<void> applicationStatsStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('bookings')
        .where('exhibitorId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      int p = 0, a = 0, r = 0;

      for (var doc in snapshot.docs) {
        final status =
            (doc.data()['status'] ?? '').toString().toLowerCase();

        if (status == 'pending') p++;
        if (status == 'approved') a++;
        if (status == 'rejected') r++;
      }

      if (!mounted) return;

      setState(() {
        total = snapshot.docs.length;
        pending = p;
        approved = a;
        rejected = r;
      });
    });
  }

  /// =========================
  /// LOGOUT (FIXED – DO NOT TOUCH OTHERS)
  /// =========================
  Future<void> handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  /// =========================
  /// STAT CARD
  /// =========================
  Widget statCard(String title, String value, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: textColor)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  /// =========================
  /// ACTION CARD
  /// =========================
  Widget actionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: primaryColor),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// =========================
  /// BUILD
  /// =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.black,
        title: const Text('Home'),
      ),

      /// ===== DRAWER =====
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: primaryColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Eventra',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      exhibitorName,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              ListTile(
                leading: Icon(Icons.home, color: primaryColor),
                title: const Text('Home'),
                onTap: () => Navigator.pop(context),
              ),

              ListTile(
                leading: Icon(Icons.search, color: primaryColor),
                title: const Text('Browse Exhibitions'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BrowsePage()),
                  );
                },
              ),

              ListTile(
                leading: Icon(Icons.description, color: primaryColor),
                title: const Text('My Applications'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MyApplicationPage()),
                  );
                },
              ),

              const Spacer(),

              /// ===== LOGOUT (FIXED) =====
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context); // close drawer

                  await Future.delayed(
                      const Duration(milliseconds: 300));

                  await handleLogout(context);
                },
              ),
            ],
          ),
        ),
      ),

      /// ===== BODY =====
      body: StreamBuilder(
        stream: applicationStatsStream(),
        builder: (context, snapshot) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi $exhibitorName!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage your booth applications and discover new exhibitions.',
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: statCard(
                        'Total Applications',
                        '$total',
                        cardColor,
                        Colors.black,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: statCard(
                        'Pending',
                        '$pending',
                        Colors.orange.shade100,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: statCard(
                        'Approved',
                        '$approved',
                        Colors.green.shade100,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: statCard(
                        'Rejected',
                        '$rejected',
                        Colors.red.shade100,
                        Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                actionCard(
                  title: 'Browse Events',
                  subtitle: 'Discover exhibitions and book your booth',
                  icon: Icons.search,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BrowsePage()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                actionCard(
                  title: 'My Applications',
                  subtitle: 'View and track your booth applications',
                  icon: Icons.description,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MyApplicationPage()),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
