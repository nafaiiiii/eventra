import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../sessions/user_session.dart';
import 'floor_plan_page.dart';
import '../guest/auth_required_page.dart';
import 'colors.dart';
import 'browse_page.dart';
import 'my_application_page.dart';
import 'exhibitor_home_screen.dart';

class EventDetailsPage extends StatefulWidget {
  final String exhibitionId;
  final String exhibitionTitle;

  const EventDetailsPage({
    super.key,
    required this.exhibitionId,
    required this.exhibitionTitle,
  });

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  Map<String, dynamic>? exhibition;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchExhibition();
  }

  Future<void> fetchExhibition() async {
    final doc = await FirebaseFirestore.instance
        .collection('exhibitions')
        .doc(widget.exhibitionId)
        .get();

    if (doc.exists) {
      setState(() {
        exhibition = doc.data();
        loading = false;
      });
    }
  }

  String formatDate(Timestamp ts) {
    return DateFormat('dd MMM yyyy').format(ts.toDate());
  }

  Future<void> handleLogout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final exhibitorName = user?.displayName ?? 'Exhibitor';

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exhibitorName,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
                            ListTile(
                leading: const Icon(Icons.search, color: primaryColor),
                title: const Text('Home'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ExhibitorHomePage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.search, color: primaryColor),
                title: const Text('Browse Exhibitions'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BrowsePage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.description, color: primaryColor),
                title: const Text('My Applications'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyApplicationPage()),
                  );
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => handleLogout(context),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: Text(widget.exhibitionTitle, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 0, 0, 0)), 
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // <-- Back to Browse Row
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      children: [
                        Icon(Icons.arrow_back, color: primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Back to Browse Exhibitions',
                          style: TextStyle(
                              color: primaryColor, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // COVER IMAGE
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      image: (exhibition?['coverImageUrl'] ?? '').isNotEmpty
                          ? DecorationImage(
                              image:
                                  NetworkImage(exhibition!['coverImageUrl']),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: (exhibition?['coverImageUrl'] ?? '').isEmpty
                        ? Center(
                            child: Text(
                              'No Cover Image',
                              style: TextStyle(
                                  color: textSecondary, fontSize: 16),
                            ),
                          )
                        : null,
                  ),

                  const SizedBox(height: 16),

                  // TITLE
                  Text(
                    exhibition?['title'] ?? widget.exhibitionTitle,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textPrimary),
                  ),
                  const SizedBox(height: 8),

                  // LOCATION
                  Row(
                    children: [
                      Icon(Icons.location_pin, size: 16, color: textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          exhibition?['location'] ?? '',
                          style: TextStyle(color: textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // DATE
                  Row(
                    children: [
                      Icon(Icons.calendar_month,
                          size: 16, color: textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        exhibition != null
                            ? '${formatDate(exhibition!['startDate'])} - ${formatDate(exhibition!['endDate'])}'
                            : 'No date',
                        style: TextStyle(color: textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ABOUT
                  Text(
                    'About',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    exhibition?['description'] ?? '',
                    style: TextStyle(fontSize: 16, color: textSecondary),
                  ),

                  const SizedBox(height: 30),

                  // ROLE BASED CTA
                  if (UserSession.isExhibitorLoggedIn)
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FloorPlanPage(
                                exhibitionId: widget.exhibitionId,
                                exhibitionTitle: widget.exhibitionTitle,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                        ),
                        child: const Text('View Floor Plan'),
                      ),
                    )
                  else
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Login as exhibitor to book a booth.',
                            style:
                                TextStyle(color: textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AuthRequiredPage(),
                                ),
                              );
                            },
                            child: const Text('Login as Exhibitor'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
