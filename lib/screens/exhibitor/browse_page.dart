import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'event_details_page.dart';
import 'colors.dart'; // <-- your colors.dart
import 'exhibitor_home_screen.dart';
import 'my_application_page.dart'; // ✅ import MyApplicationPage

class BrowsePage extends StatelessWidget {
  const BrowsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text('Browse'),
      ),

      /// ===== DRAWER =====
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: primaryColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text(
                      'Eventra',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Exhibitor',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // ===== Home =====
              ListTile(
                leading: Icon(Icons.home, color: primaryColor),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pop(context); // close drawer
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ExhibitorHomePage()),
                  );
                },
              ),

              // ===== Browse =====
              ListTile(
                leading: Icon(Icons.search, color: primaryColor),
                title: const Text('Browse Exhibitions'),
                onTap: () => Navigator.pop(context), // stay on same page
              ),

              // ===== My Applications =====
              ListTile(
                leading: Icon(Icons.description, color: primaryColor),
                title: const Text('My Applications'),
                onTap: () {
                  Navigator.pop(context); // close drawer
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MyApplicationPage()),
                  );
                },
              ),

              const Spacer(),

              // ===== Logout =====
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  // Implement logout if needed
                },
              ),
            ],
          ),
        ),
      ),

      /// ===== BODY =====
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('exhibitions')
            .where('isPublished', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No exhibitions available at the moment.',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final exhibitions = snapshot.data!.docs;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Browse Exhibitions',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Find exhibitions and book your booth',
                  style: TextStyle(color: textSecondary),
                ),
                const Divider(height: 30),

                // ===== LIST OF EXHIBITIONS =====
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: exhibitions.length,
                  itemBuilder: (context, index) {
                    final data =
                        exhibitions[index].data() as Map<String, dynamic>;

                    final String title = data['title'] ?? 'Untitled';
                    final String location = data['location'] ?? 'Unknown location';
                    final String coverImageUrl = data['coverImageUrl'] ?? '';

                    final Timestamp? startTs = data['startDate'];
                    final Timestamp? endTs = data['endDate'];

                    String dateText = 'No date';
                    if (startTs != null && endTs != null) {
                      final start = startTs.toDate();
                      final end = endTs.toDate();
                      dateText =
                          '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
                    }

                    return _eventCard(
                      context: context,
                      exhibitionId: exhibitions[index].id,
                      exhibitionTitle: title,
                      location: location,
                      date: dateText,
                      coverImageUrl: coverImageUrl,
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

  /// ==============================
  /// EVENT CARD WIDGET
  /// ==============================
  Widget _eventCard({
    required BuildContext context,
    required String exhibitionId,
    required String exhibitionTitle,
    required String location,
    required String date,
    required String coverImageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: coverImageUrl.isNotEmpty
                ? Image.network(
                    coverImageUrl,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 160,
                    width: double.infinity,
                    color: cardSurface,
                    child: const Center(
                      child: Text(
                        'No Cover Image',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            exhibitionTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.location_pin, size: 16, color: textPrimary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(location, style: TextStyle(color: textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.calendar_month, size: 16, color: textPrimary),
              const SizedBox(width: 4),
              Text(date, style: TextStyle(color: textPrimary)),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: BorderSide(color: primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailsPage(
                      exhibitionId: exhibitionId,
                      exhibitionTitle: exhibitionTitle,
                    ),
                  ),
                );
              },
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }
}
