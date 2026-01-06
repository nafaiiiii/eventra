import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'colors.dart';
import 'browse_page.dart';
import 'exhibitor_home_screen.dart';
import '../auth/login_screen.dart'; // ✅ Import LoginPage

class MyApplicationPage extends StatelessWidget {
  const MyApplicationPage({super.key});

  // ================= STATUS COLOR =================
  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String formatDate(Timestamp? timestamp) {
    if (timestamp == null) return '-';
    final d = timestamp.toDate();
    return '${d.day}/${d.month}/${d.year}';
  }

  Future<String> fetchBoothName(String exhibitionId, String boothId) async {
    if (exhibitionId.isEmpty || boothId.isEmpty) return 'Unknown Booth';

    final doc = await FirebaseFirestore.instance
        .collection('exhibitions')
        .doc(exhibitionId)
        .get();

    if (!doc.exists) return 'Unknown Booth';

    final booths =
        List<Map<String, dynamic>>.from(doc.data()?['booths'] ?? []);

    final booth =
        booths.firstWhere((b) => b['id'] == boothId, orElse: () => {});
    return booth['name'] ?? 'Unnamed Booth';
  }

  Future<String> fetchExhibitionName(String exhibitionId) async {
    if (exhibitionId.isEmpty) return 'Unnamed Exhibition';

    final doc = await FirebaseFirestore.instance
        .collection('exhibitions')
        .doc(exhibitionId)
        .get();

    if (!doc.exists) return 'Unnamed Exhibition';
    return doc.data()?['title'] ?? 'Unnamed Exhibition';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // 🚨 SAFETY NET
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    final uid = user.uid;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.black,
        title: const Text('My Applications'),
      ),

      /// ===== DRAWER =====
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: primaryColor),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Eventra',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Exhibitor',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              ListTile(
                leading: Icon(Icons.home, color: primaryColor),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ExhibitorHomePage()),
                  );
                },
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
                onTap: () => Navigator.pop(context),
              ),

              const Spacer(),

              // ===== LOGOUT (FIXED) =====
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();

                  if (!context.mounted) return;

                  // ✅ Use MaterialPageRoute instead of pushNamed
                  Navigator.of(context, rootNavigator: true)
                      .pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),

      /// ===== BODY =====
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Track the status of your booth applications.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .where('exhibitorId', isEqualTo: uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                        child: Text('No applications found.'));
                  }

                  return ListView.separated(
                    itemCount: snapshot.data!.docs.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final data = snapshot.data!.docs[i].data()
                          as Map<String, dynamic>;

                      final boothId =
                          (data['boothId'] ?? '').toString();
                      final exhibitionId =
                          (data['exhibitionId'] ?? '').toString();
                      final status =
                          (data['status'] ?? 'Pending').toString();
                      final rejectReason =
                          (data['rejectReason'] ?? '').toString();

                      return FutureBuilder<List<String>>(
                        future: Future.wait([
                          fetchBoothName(exhibitionId, boothId),
                          fetchExhibitionName(exhibitionId),
                        ]),
                        builder: (context, snap) {
                          final boothName =
                              snap.data?[0] ?? 'Loading...';
                          final exhibitionName =
                              snap.data?[1] ?? 'Loading...';

                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$exhibitionName - $boothName',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  data['companyName'] ?? '-',
                                   style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Submitted: ${formatDate(data['createdAt'])}',
                                      style:
                                          const TextStyle(fontSize: 12),
                                    ),
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6),
                                      decoration: BoxDecoration(
                                        color: statusColor(status)
                                            .withOpacity(0.15),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          color:
                                              statusColor(status),
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (rejectReason.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding:
                                        const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.red
                                          .withOpacity(0.15),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Reject Reason: $rejectReason',
                                      style: const TextStyle(
                                          color: Colors.red),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
