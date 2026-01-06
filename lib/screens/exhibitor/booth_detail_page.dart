import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';
import 'application_form_page.dart';

class BoothDetailPage extends StatelessWidget {
  final String exhibitionId;
  final String boothId;
  final String boothName;
  final String exhibitionName;
  final double boothPrice; // ✅ Add this

  const BoothDetailPage({
    super.key,
    required this.exhibitionId,
    required this.boothId,
    required this.boothName,
    required this.exhibitionName,
    required this.boothPrice, // ✅ Add this
  });

  Widget infoRow(String label, String value) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black),
          ),
          alignment: Alignment.center,
          child: const Text(
            'X',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(
              value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppHeader(),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              boothName,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              exhibitionName,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        Chip(
                          label: const Text('available'),
                          backgroundColor: Colors.white,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // INFO ROWS
                    infoRow('Type', 'VIP'),
                    const SizedBox(height: 14),
                    infoRow('Size', '12 x 12 ft'),
                    const SizedBox(height: 14),
                    infoRow('Price', 'RM${boothPrice.toStringAsFixed(2)}'), // ✅ Updated

                    const Divider(height: 30),

                    // AMENITIES
                    const Text(
                      'Included Amenities',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    const Text('✓ Wifi'),
                    const Text('✓ Power Outlets'),
                    const Text('✓ Storage'),
                    const Text('✓ 2 Tables'),
                    const Text('✓ 2 Chairs'),

                    const SizedBox(height: 20),

                    // WHAT'S INCLUDED
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "What’s Included",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          SizedBox(height: 8),
                          Text('• Access to event for exhibition duration'),
                          Text('• Basic booth setup and teardown assistance'),
                          Text('• Company name on event directory'),
                          Text('• Exhibitor badges for up to 5 members'),
                          Text('• Marketing materials in event guide'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // BOOK NOW BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ApplicationFormPage(
                                exhibitionId: exhibitionId,
                                boothId: boothId,
                                boothName: boothName,
                                exhibitionTitle: exhibitionName,
                                boothPrice: boothPrice, // ✅ Pass here
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'Book Now',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
