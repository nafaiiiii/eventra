import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class ReviewDetailsPage extends StatefulWidget {
  final Map<String, dynamic> application;

  const ReviewDetailsPage({super.key, required this.application});

  @override
  State<ReviewDetailsPage> createState() => _ReviewDetailsPageState();
}

class _ReviewDetailsPageState extends State<ReviewDetailsPage> {
  late String status;
  String? rejectReason;

  final firestore = FirebaseFirestore.instance;
  final _reasonController = TextEditingController();

  Map<String, dynamic>? boothInfo;

  @override
  void initState() {
    super.initState();
    status = widget.application['status'] ?? 'Pending';
    rejectReason = widget.application['rejectReason'];
    _fetchBoothInfo();
  }

  Future<void> _fetchBoothInfo() async {
    try {
      final exhibitionId = widget.application['exhibitionId'];
      final boothId = widget.application['boothId'];

      final doc = await firestore.collection('exhibitions').doc(exhibitionId).get();
      if (!doc.exists) return;

      final booths = List<Map<String, dynamic>>.from(doc.data()?['booths'] ?? []);
      final booth = booths.firstWhere((b) => b['id'] == boothId, orElse: () => {});
      setState(() => boothInfo = booth);
    } catch (e) {
      print('Error fetching booth info: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List addOns = List.from(widget.application['addons'] ?? []);

    return Scaffold(
      backgroundColor: const Color(0xFFF0EEF7),
      appBar: AppBar(
        title: const Text('Application Details'),
        backgroundColor: const Color(0xFFE1D8EB),
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(status),
              backgroundColor: _statusColor(status).withOpacity(0.15),
              labelStyle: TextStyle(color: _statusColor(status), fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            /// CARD 1: Company Details
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _field('Company Name', widget.application['companyName']),
                  _field('Contact Person', widget.application['contactPerson']),
                  _field('Business Description', widget.application['businessDescription']),
                  _field('Showcase Description', widget.application['exhibitDescription']),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// CARD 2: Booth Details
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _field('Event', widget.application['exhibitionTitle']),
                  _field('Booth', boothInfo != null ? boothInfo!['name'] : 'Loading...'),
                  _field('Type', boothInfo != null ? boothInfo!['type'] : '-'),
                  _field('Size', boothInfo != null ? boothInfo!['size']?.toString() : '-'),
                  _field('Price', boothInfo != null ? 'RM ${boothInfo!['price']}' : '-'),
                  const SizedBox(height: 12),
                  const Text('Additional Services', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (addOns.isEmpty)
                    const Text('- None selected')
                  else
                    ...addOns.map((service) => _service(service)),
                ],
              ),
            ),

            if (rejectReason != null && rejectReason!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Reject Reason: $rejectReason', style: const TextStyle(color: Colors.red)),
              ),
            ],

            const SizedBox(height: 24),

            /// ACTION BUTTONS
            Wrap(
              runSpacing: 12,
              children: [
                _actionButton('Approve Application', Colors.green, status == 'Pending' ? _approve : null),
                _actionButton('Reject Application', Colors.red, status == 'Pending' ? _reject : null),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ================= ACTIONS =================

  Future<void> _approve() async {
    final docId = widget.application['bookingId'];
    final exhibitionId = widget.application['exhibitionId'];
    final boothId = widget.application['boothId'];

    await firestore.collection('bookings').doc(docId).update({
      'status': 'Approved',
      'rejectReason': null,
    });

    final exhibitionRef = firestore.collection('exhibitions').doc(exhibitionId);
    final snap = await exhibitionRef.get();
    if (snap.exists) {
      final booths = List<Map<String, dynamic>>.from(snap.data()?['booths'] ?? []);
      for (var b in booths) {
        if (b['id'] == boothId) b['isBooked'] = true;
      }
      await exhibitionRef.update({'booths': booths});
    }

    setState(() {
      status = 'Approved';
      rejectReason = null;
    });
  }

  void _reject() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Application'),
        content: TextField(
          controller: _reasonController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Enter reject reason'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final docId = widget.application['bookingId'];
              final exhibitionId = widget.application['exhibitionId'];
              final boothId = widget.application['boothId'];
              final reason = _reasonController.text.trim();

              await firestore.collection('bookings').doc(docId).update({
                'status': 'Rejected',
                'rejectReason': reason,
              });

              final exhibitionRef = firestore.collection('exhibitions').doc(exhibitionId);
              final snap = await exhibitionRef.get();
              if (snap.exists) {
                final booths = List<Map<String, dynamic>>.from(snap.data()?['booths'] ?? []);
                for (var b in booths) {
                  if (b['id'] == boothId) b['isBooked'] = false;
                }
                await exhibitionRef.update({'booths': booths});
              }

              setState(() {
                status = 'Rejected';
                rejectReason = reason;
              });

              Navigator.pop(context);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  /// ================= UI HELPERS =================

  Widget _field(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(value ?? '-'),
          ),
        ],
      ),
    );
  }

  Widget _service(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.check, size: 18),
          const SizedBox(width: 6),
          Text(text),
        ],
      ),
    );
  }

  Widget _actionButton(String text, Color color, VoidCallback? onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(vertical: 14)),
        child: Text(text),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
