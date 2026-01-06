import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/app_header.dart';

// Guest
import '../guest/guest_home_screen.dart';
import 'browse_page.dart';
import 'event_details_page.dart';
import 'floor_plan_page.dart';
import '../guest/auth_required_page.dart';

// Exhibitor
import '../auth/login_screen.dart';
import '../auth/signup_screen.dart';
import 'exhibitor_home_screen.dart';
import 'booth_detail_page.dart';
import 'application_form_page.dart';
import 'booking_success_page.dart';

class ShowcasePage extends StatelessWidget {
  const ShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppHeader(),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('exhibitions')
                  .where('isPublished', isEqualTo: true)
                  .orderBy('startDate')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('No exhibitions available at the moment.'),
                  );
                }

                final exhibitions = snapshot.data!.docs;

                // Static pages
                final pages = <Map<String, Widget>>[
                  {'Index (Guest)': const IndexPage()},
                  {'Browse Exhibitions': const BrowsePage()},
                  {'Auth Required': const AuthRequiredPage()},
                  {'Login': const LoginPage()},
                  {'Register': const RegisterPage()},
                  {'Exhibitor Dashboard': const ExhibitorHomePage()},
                  {'✅ Booking Success': const BookingSuccessPage()},
                ];

                // Dynamic exhibition pages
                for (var doc in exhibitions) {
                  final data = doc.data() as Map<String, dynamic>;
                  final exhibitionId = doc.id;
                  final exhibitionTitle = data['title'] ?? 'Untitled';

                  // Event Details
                  pages.add({
                    'Event Details: $exhibitionTitle': EventDetailsPage(
                      exhibitionId: exhibitionId,
                      exhibitionTitle: exhibitionTitle,
                    ),
                  });

                  // Floor Plan
                  pages.add({
                    'Floor Plan: $exhibitionTitle': FloorPlanPage(
                      exhibitionId: exhibitionId,
                      exhibitionTitle: exhibitionTitle,
                    ),
                  });

                  // Booths
                  final booths = List<Map<String, dynamic>>.from(data['booths'] ?? []);
                  for (var booth in booths) {
                    final boothId = booth['id'] ?? '';
                    final boothName = booth['name'] ?? 'Booth';
                    final double boothPrice = (booth['price'] ?? 0.0).toDouble();

                    // Booth Detail
                    pages.add({
                      'Booth: $boothName': BoothDetailPage(
                        exhibitionId: exhibitionId,
                        boothId: boothId,
                        boothName: boothName,
                        exhibitionName: exhibitionTitle,
                        boothPrice: boothPrice, // ✅ Pass price here
                      ),
                    });

                    // Application Form
                    pages.add({
                      'Apply: $boothName': ApplicationFormPage(
                        exhibitionId: exhibitionId,
                        exhibitionTitle: exhibitionTitle,
                        boothId: boothId,
                        boothName: boothName,
                        boothPrice: boothPrice, // ✅ Pass price here
                      ),
                    });
                  }
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: pages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final title = pages[i].keys.first;
                    final page = pages[i].values.first;

                    return ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => page),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(title),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
