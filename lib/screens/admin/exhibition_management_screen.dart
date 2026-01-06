import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_colors.dart';
import 'dashboard_screen.dart';
import 'create_exhibitions.dart';

class ExhibitionManagementScreen extends StatefulWidget {
  const ExhibitionManagementScreen({super.key});

  @override
  State<ExhibitionManagementScreen> createState() =>
      _ExhibitionManagementScreenState();
}

class _ExhibitionManagementScreenState
    extends State<ExhibitionManagementScreen> {
  List<Map<String, dynamic>> _exhibitions = [];
  bool _loading = true;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _ensureLoggedInAndFetch();
  }

  Future<void> _ensureLoggedInAndFetch() async {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    _fetchExhibitions();
  }

  Future<void> _fetchExhibitions() async {
    try {
      final expoSnap =
          await FirebaseFirestore.instance.collection('exhibitions').get();

      List<Map<String, dynamic>> temp = [];

      for (var doc in expoSnap.docs) {
        final data = doc.data();
        final createdBy = data['createdBy'] ?? '';

        String companyName = '';
        if (createdBy.isNotEmpty) {
          final userSnap = await FirebaseFirestore.instance
              .collection('users')
              .doc(createdBy)
              .get();
          companyName =
              userSnap.exists ? (userSnap.data()?['company'] ?? '') : '';
        }

        // TOTAL BOOTH
        int totalBooth = 0;
        if (data['booths'] != null && (data['booths'] as List).isNotEmpty) {
          totalBooth = (data['booths'] as List).length;
        }

        String dateStr = '';
        if (data['startDate'] != null && data['endDate'] != null) {
          final start = (data['startDate'] as Timestamp).toDate();
          final end = (data['endDate'] as Timestamp).toDate();
          dateStr =
              "${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}";
        }

        // isPublished
        final rawPublished = data['isPublished'];
        final bool isPublished =
            rawPublished == true || rawPublished.toString().toLowerCase() == 'true';

        temp.add({
          'id': data['id'],
          'company': companyName,
          'title': data['title'] ?? '',
          'totalBooth': totalBooth,
          'date': dateStr,
          'location': data['location'] ?? '',
          'isPublished': isPublished,
        });
      }

      setState(() {
        _exhibitions = temp;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error fetching exhibitions: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _togglePublish(String expoId, bool currentState) async {
    try {
      await FirebaseFirestore.instance
          .collection('exhibitions')
          .doc(expoId)
          .update({'isPublished': !currentState});

      setState(() {
        final index =
            _exhibitions.indexWhere((element) => element['id'] == expoId);
        if (index != -1) {
          _exhibitions[index]['isPublished'] = !currentState;
        }
      });
    } catch (e) {
      debugPrint('Error updating publish state: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _showAll ? _exhibitions : _exhibitions.take(3).toList();

    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: const AdminDrawer(),
        appBar: AppBar(
          title: const Text('Exhibition Management'),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ADD BUTTON
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const CreateExhibitionsScreenAdmin(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Add New Exhibition'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.primaryDark,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 6,
                        shadowColor: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// CURVED TABLE WITH WHITE CONTENT
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowHeight: 50,
                          headingRowColor:
                              WidgetStateProperty.all(AppColors.primary),
                          columnSpacing: 28,
                          dataRowColor: WidgetStateProperty.resolveWith(
                              (states) => Colors.white), // content white
                          columns: const [
                            DataColumn(label: TableHeader('No.')),
                            DataColumn(label: TableHeader('Organizer')),
                            DataColumn(label: TableHeader('Exhibition')),
                            DataColumn(label: TableHeader('Total Booth')),
                            DataColumn(label: TableHeader('Date')),
                            DataColumn(label: TableHeader('Location')),
                            DataColumn(label: TableHeader('Status')),
                            DataColumn(label: TableHeader('Action')),
                          ],
                          rows: rows.asMap().entries.map((entry) {
                            int index = entry.key;
                            final e = entry.value;
                            final bool published = e['isPublished'] == true;

                            return DataRow(
                              cells: [
                                DataCell(Text('${index + 1}')),
                                DataCell(Text(e['company'] ?? '')),
                                DataCell(Text(e['title'])),
                                DataCell(Text('${e['totalBooth']}')),
                                DataCell(Text(e['date'])),
                                DataCell(Text(e['location'])),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: published
                                          ? Colors.green.withOpacity(0.2)
                                          : Colors.orange.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      published
                                          ? 'Published'
                                          : 'Not Published',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: published
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  ElevatedButton(
                                    onPressed: () =>
                                        _togglePublish(e['id'], published),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: published
                                          ? Colors.orange
                                          : Colors.green,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                    ),
                                    child: Text(
                                      published ? 'Unpublish' : 'Publish',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// VIEW ALL
                    if (_exhibitions.length > 3)
                      GestureDetector(
                        onTap: () {
                          setState(() => _showAll = !_showAll);
                        },
                        child: Text(
                          _showAll ? 'Show Less ←' : 'View All →',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class TableHeader extends StatelessWidget {
  final String text;
  const TableHeader(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.white, // <-- header text white
      ),
    );
  }
}
