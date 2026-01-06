import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'review_detail.dart';
import 'colors.dart';
import 'appbar.dart';

class ReviewApplicationsPage extends StatefulWidget {
  const ReviewApplicationsPage({super.key});

  @override
  State<ReviewApplicationsPage> createState() => _ReviewApplicationsPageState();
}

class _ReviewApplicationsPageState extends State<ReviewApplicationsPage> {
  String selectedFilter = 'All';
  String searchQuery = '';

  final firestore = FirebaseFirestore.instance;

  Color statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return OrganizerScaffold(
      title: 'Application Reviews',
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: firestore
              .collection('bookings')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final allApps = snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return {
                'id': doc.id,
                'company': data['companyName'] ?? '-',
                'event': data['exhibitionTitle'] ?? '-',
                'booth': data['boothName'] ?? '-',
                'submitted': data['createdAt'] != null
                    ? (data['createdAt'] as Timestamp)
                        .toDate()
                        .toString()
                        .split(' ')[0]
                    : '-',
                'status': data['status'] ?? 'Pending',
                'data': data,
              };
            }).toList();

            final filteredList = allApps.where((app) {
              final matchSearch = app.values.any((v) =>
                  v.toString().toLowerCase().contains(searchQuery.toLowerCase()));
              final matchFilter =
                  selectedFilter == 'All' || app['status'] == selectedFilter;
              return matchSearch && matchFilter;
            }).toList();

            int countStatus(String status) =>
                allApps.where((a) => a['status'] == status).length;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ================= SUMMARY CARDS =================
                  LayoutBuilder(
                    builder: (context, constraints) {
                      int count = constraints.maxWidth < 600
                          ? 2
                          : (constraints.maxWidth < 1000 ? 3 : 4);
                      return GridView.count(
                        crossAxisCount: count,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _infoCard('Total', allApps.length.toString(),
                              color: Colors.blue.shade700),
                          _infoCard('Pending', countStatus('Pending').toString(),
                              color: Colors.orange.shade400),
                          _infoCard('Approved', countStatus('Approved').toString(),
                              color: Colors.green.shade400),
                          _infoCard('Rejected', countStatus('Rejected').toString(),
                              color: Colors.red.shade400),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  /// ================= SEARCH =================
                  TextField(
                    onChanged: (v) => setState(() => searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search company, event or booth',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// ================= FILTER =================
                  Wrap(
                    spacing: 8,
                    children: ['All', 'Pending', 'Approved', 'Rejected']
                        .map((f) {
                      return ChoiceChip(
                        label: Text(f),
                        selected: selectedFilter == f,
                        onSelected: (_) => setState(() => selectedFilter = f),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  /// ================= TABLE =================
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05), blurRadius: 5)
                      ],
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor:
                            WidgetStateProperty.all(Colors.blue.shade900),
                        headingTextStyle: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                        columns: const [
                          DataColumn(label: Text('#')), // numbering
                          DataColumn(label: Text('Company')),
                          DataColumn(label: Text('Event')),
                          DataColumn(label: Text('Booth')),
                          DataColumn(label: Text('Submitted')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: List.generate(filteredList.length, (index) {
                          final app = filteredList[index];
                          return DataRow(cells: [
                            DataCell(Text((index + 1).toString())), // numbering
                            DataCell(Text(app['company'])),
                            DataCell(Text(app['event'])),
                            DataCell(Text(app['booth'])),
                            DataCell(Text(app['submitted'])),
                            DataCell(Chip(
                              label: Text(app['status']),
                              backgroundColor: statusColor(app['status'])
                                  .withOpacity(0.15),
                              labelStyle:
                                  TextStyle(color: statusColor(app['status'])),
                            )),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.remove_red_eye),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReviewDetailsPage(
                                          application: app['data']),
                                    ),
                                  ).then((_) => setState(() {}));
                                },
                              ),
                            ),
                          ]);
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// ===================== INFO CARD =====================
  Widget _infoCard(String title, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? secondaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }
}
