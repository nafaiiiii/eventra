import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_colors.dart';
import 'dashboard_screen.dart';

class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({super.key});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool _showSummary = true;
  bool _loading = true;

  List<Map<String, dynamic>> _summaryList = [];
  List<Map<String, dynamic>> _bookingList = [];
  List<Map<String, dynamic>> _filteredBookingList = [];

  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _ensureLoggedInAndFetch();
  }

  Future<void> _ensureLoggedInAndFetch() async {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    await _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final exhibitionSnap = await FirebaseFirestore.instance
          .collection('exhibitions')
          .where('isPublished', isEqualTo: true)
          .get();

      final bookingSnap =
          await FirebaseFirestore.instance.collection('bookings').get();

      final Map<String, int> bookingCounter = {};
      final List<Map<String, dynamic>> bookings = [];

      for (var doc in bookingSnap.docs) {
        final data = doc.data();
        final exhibitionId = data['exhibitionId'];

        if (exhibitionId != null) {
          bookingCounter[exhibitionId] =
              (bookingCounter[exhibitionId] ?? 0) + 1;
        }

        double totalPrice = 0.0;
        if (data['totalPrice'] != null) {
          if (data['totalPrice'] is num) {
            totalPrice = (data['totalPrice'] as num).toDouble();
          } else if (data['totalPrice'] is String) {
            totalPrice = double.tryParse(data['totalPrice']) ?? 0.0;
          }
        }

        bookings.add({
          'company': data['companyName'] ?? '',
          'booth': data['boothName'] ?? '',
          'exhibitionId': exhibitionId ?? '',
          'exhibitionTitle': data['exhibitionTitle'] ?? '',
          'status': data['status'] ?? 'Pending',
          'totalPrice': totalPrice,
          'boothPrice': (data['boothPrice'] ?? 0).toDouble(),
          'addons': List<String>.from(data['addons'] ?? []),
        });
      }

      final summary = exhibitionSnap.docs.map((doc) {
        return {
          'id': doc.id,
          'title': doc['title'] ?? 'Untitled',
          'count': bookingCounter[doc.id] ?? 0,
        };
      }).toList();

      setState(() {
        _summaryList = summary;
        _bookingList = bookings;
        _filteredBookingList = bookings;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error: $e');
      setState(() => _loading = false);
    }
  }

  void _filterBookings(String value) {
    setState(() {
      _searchText = value.toLowerCase();
      _filteredBookingList = _bookingList.where((b) {
        return b['company'].toLowerCase().contains(_searchText) ||
            b['booth'].toLowerCase().contains(_searchText) ||
            b['exhibitionTitle'].toLowerCase().contains(_searchText);
      }).toList();
    });
  }

  void _showQuotation(Map<String, dynamic> booking) {
    final boothPrice = booking['boothPrice'] ?? 0.0;
    final addons = booking['addons'] as List<String>;
    final addonPrice = 50.0;
    final addonsTotal = addons.length * addonPrice;
    final total = boothPrice + addonsTotal;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Quotation - ${booking['company']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booth Price: RM${boothPrice.toStringAsFixed(2)}'),
            const SizedBox(height: 6),
            Text('Addons:'),
            if (addons.isEmpty)
              const Text('- None')
            else
              ...addons.map(
                  (a) => Text('- $a: RM${addonPrice.toStringAsFixed(2)}')),
            const Divider(),
            Text('Total: RM${total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        drawer: const AdminDrawer(),
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Booking Details'),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.white,
              child: Row(
                children: [
                  _tabButton(
                    text: 'Booking Summary',
                    active: _showSummary,
                    onTap: () => setState(() => _showSummary = true),
                  ),
                  const SizedBox(width: 16),
                  _tabButton(
                    text: 'Booking List',
                    active: !_showSummary,
                    onTap: () => setState(() => _showSummary = false),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _showSummary
                      ? _buildSummary()
                      : _buildBookingList(),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= SUMMARY CARDS (FIXED OVERFLOW) =================
  Widget _buildSummary() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: GridView.builder(
              physics:
                  const NeverScrollableScrollPhysics(), 
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.9, // reduce card height
              ),
              itemCount: _summaryList.length,
              itemBuilder: (_, i) {
                final item = _summaryList[i];
                final count = item['count'] as int;

                double totalSales = 0.0;
                for (var booking in _bookingList) {
                  if (booking['exhibitionId'] == item['id']) {
                    totalSales += booking['totalPrice'] ?? 0.0;
                  }
                }

                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Total Sales',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'RM${totalSales.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: count == 0
                                ? Colors.grey.withOpacity(0.2)
                                : Colors.green.withOpacity(0.2),
                            child: Text(
                              '$count',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text('Bookings',
                              style: TextStyle(color: Colors.grey))
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// ================= BOOKING LIST =================
  Widget _buildBookingList() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextField(
              onChanged: _filterBookings,
              decoration: InputDecoration(
                hintText: 'Search company / booth / exhibition...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width - 32),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: DataTable(
                    headingRowColor:
                        WidgetStateProperty.all(AppColors.primary),
                    dataRowColor:
                        WidgetStateProperty.all(AppColors.white),
                    columns: const [
                      DataColumn(
                          label: Text('#',
                              style: TextStyle(color: Colors.white))),
                      DataColumn(
                          label: Text('COMPANY',
                              style: TextStyle(color: Colors.white))),
                      DataColumn(
                          label: Text('BOOTH',
                              style: TextStyle(color: Colors.white))),
                      DataColumn(
                          label: Text('EXHIBITION',
                              style: TextStyle(color: Colors.white))),
                      DataColumn(
                          label: Text('STATUS',
                              style: TextStyle(color: Colors.white))),
                      DataColumn(
                          label: Text('TOTAL',
                              style: TextStyle(color: Colors.white))),
                      DataColumn(
                          label: Text('DETAILS',
                              style: TextStyle(color: Colors.white))),
                    ],
                    rows: List.generate(_filteredBookingList.length, (index) {
                      final b = _filteredBookingList[index];
                      Color statusColor;
                      Color statusBg;

                      switch (b['status']) {
                        case 'Approved':
                          statusColor = Colors.green;
                          statusBg = Colors.green.withOpacity(0.15);
                          break;
                        case 'Rejected':
                          statusColor = Colors.red;
                          statusBg = Colors.red.withOpacity(0.15);
                          break;
                        default:
                          statusColor = Colors.orange;
                          statusBg = Colors.orange.withOpacity(0.15);
                      }

                      return DataRow(cells: [
                        DataCell(Text('${index + 1}')),
                        DataCell(Text(b['company'])),
                        DataCell(Text(b['booth'])),
                        DataCell(Text(b['exhibitionTitle'])),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            b['status'],
                            style: TextStyle(
                                color: statusColor, fontWeight: FontWeight.w600),
                          ),
                        )),
                        DataCell(Text(
                            'RM${(b['totalPrice'] ?? 0.0).toStringAsFixed(2)}')),
                        DataCell(
                          ElevatedButton(
                            onPressed: () => _showQuotation(b),
                            child: const Text('View'),
                          ),
                        ),
                      ]);
                    }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String text,
    required bool active,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? AppColors.primaryDark : AppColors.white,
        foregroundColor: active ? AppColors.white : AppColors.primaryDark,
        elevation: 0,
      ),
      child: Text(text),
    );
  }
}
