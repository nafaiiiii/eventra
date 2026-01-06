import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'dashboard_screen.dart';
import 'app_colors.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  bool loading = true;

  List<Map<String, dynamic>> organizers = [];
  List<Map<String, dynamic>> exhibitors = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    final snap = await FirebaseFirestore.instance.collection('users').get();

    final org = <Map<String, dynamic>>[];
    final exh = <Map<String, dynamic>>[];

    for (var doc in snap.docs) {
      final data = doc.data();
      data['docId'] = doc.id; // IMPORTANT for delete

      if (data['role'] == 'organizer') {
        org.add(data);
      } else if (data['role'] == 'exhibitor') {
        exh.add(data);
      }
    }

    setState(() {
      organizers = org;
      exhibitors = exh;
      loading = false;
    });
  }

  String formatDate(Timestamp? ts) {
    if (ts == null) return '-';
    return DateFormat('dd/MM/yyyy').format(ts.toDate());
  }

  Future<void> deleteUser(String docId) async {
    await FirebaseFirestore.instance.collection('users').doc(docId).delete();
    fetchUsers();
  }

  void confirmDelete(String docId, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await deleteUser(docId);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        drawer: const AdminDrawer(),
        appBar: AppBar(
          title: const Text('User Management'),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
        ),
        backgroundColor: AppColors.background,
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Organizers'),
                    const SizedBox(height: 12),
                    _userTable(organizers),

                    const SizedBox(height: 28),
                    Opacity(
                      opacity: 0.6,
                      child: Divider(
                        thickness: 1.2,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 28),

                    _sectionTitle('Exhibitors'),
                    const SizedBox(height: 12),
                    _userTable(exhibitors),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryDark,
      ),
    );
  }

  /// ================= USER TABLE =================
  Widget _userTable(List<Map<String, dynamic>> users) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14), // 🔥 CURVE HEADER
      child: Container(
        color: AppColors.white,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor:
                WidgetStateProperty.all(AppColors.primary),
            columnSpacing: 22,
            columns: const [
              DataColumn(label: TableHeader('#')),
              DataColumn(label: TableHeader('Name')),
              DataColumn(label: TableHeader('Email')),
              DataColumn(label: TableHeader('Company')),
              DataColumn(label: TableHeader('Created At')),
              DataColumn(label: TableHeader('Action')), // 🔥 NEW
            ],
            rows: List.generate(users.length, (index) {
              final u = users[index];

              return DataRow(
                cells: [
                  DataCell(Text('${index + 1}')),
                  DataCell(Text(u['name'] ?? '-')),
                  DataCell(Text(u['email'] ?? '-')),
                  DataCell(Text(u['company'] ?? '-')),
                  DataCell(Text(formatDate(u['createdAt']))),
                  DataCell(
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red,
                      onPressed: () =>
                          confirmDelete(u['docId'], u['name'] ?? ''),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// ================= HEADER =================
class TableHeader extends StatelessWidget {
  final String text;
  const TableHeader(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      ),
    );
  }
}
