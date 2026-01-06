// FILE: lib/pages/admin/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'app_colors.dart';

// Pages
import 'exhibition_management_screen.dart';
import 'booking_details_screen.dart';
import 'floor_plan_screen.dart';
import 'user_management_screen.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: const AdminDrawer(),
        appBar: AppBar(
          title: const Text('Dashboard'),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ================= STAT CARDS =================
              LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 700;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _cardWrapper(
                        isMobile,
                        StatCard(
                          title: 'Upcoming Events',
                          stream: FirebaseFirestore.instance
                              .collection('exhibitions')
                              .where('isPublished', isEqualTo: false)
                              .snapshots(),
                          color: AppColors.accent,
                          icon: Icons.schedule,
                        ),
                      ),
                      _cardWrapper(
                        isMobile,
                        StatCard(
                          title: 'Ongoing Events',
                          stream: FirebaseFirestore.instance
                              .collection('exhibitions')
                              .where('isPublished', isEqualTo: true)
                              .snapshots(),
                          color: AppColors.secondary,
                          icon: Icons.play_circle_outline,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),

              // ================= LINE CHART =================
              LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 1000;
                  return isMobile
                      ? const RegistrationByHourLineChart()
                      : const Row(
                          children: [
                            Expanded(child: RegistrationByHourLineChart()),
                          ],
                        );
                },
              ),

              // ================= PIE CHART =================
              const UsersRolePieChart(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardWrapper(bool isMobile, Widget child) {
    return SizedBox(
      width: isMobile ? double.infinity : 260,
      height: 150,
      child: child,
    );
  }
}

/// ================= STAT CARD =================
class StatCard extends StatelessWidget {
  final String title;
  final Stream<QuerySnapshot> stream;
  final Color color;
  final IconData icon;

  const StatCard({
    super.key,
    required this.title,
    required this.stream,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {
          int count = 0;
          if (snapshot.hasData) {
            count = snapshot.data!.docs.length;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  Icon(icon, color: AppColors.primaryDark),
                ],
              ),
              const Spacer(),
              Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Live from Firestore',
                style: TextStyle(fontSize: 11),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// ================= REGISTRATION BY HOUR LINE CHART =================
class RegistrationByHourLineChart extends StatelessWidget {
  const RegistrationByHourLineChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'User Registration Activity by Hour',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 300,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No data available'));
                }

                // Ambil jam yang ada user daftar
                final Map<int, int> hourlyMap = {};
                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>?;
                  if (data == null) continue;
                  final ts = data['createdAt'];
                  if (ts == null) continue;

                  DateTime date;
                  if (ts is Timestamp) date = ts.toDate();
                  else if (ts is DateTime) date = ts;
                  else continue;

                  hourlyMap[date.hour] = (hourlyMap[date.hour] ?? 0) + 1;
                }

                // Sort jam
                final sortedHours = hourlyMap.keys.toList()..sort();

                // Buat FlSpot
                final spots = sortedHours
                    .map((hour) => FlSpot(hour.toDouble(), hourlyMap[hour]!.toDouble()))
                    .toList();

                // Cari max Y untuk scale
                final maxY = (hourlyMap.values.isEmpty
                        ? 1
                        : (hourlyMap.values.reduce((a, b) => a > b ? a : b)))
                    .toDouble() +
                    1;

                return LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY,
                    gridData: FlGridData(show: true),
                    borderData: FlBorderData(show: true),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 32,
                          getTitlesWidget: (value, _) {
                            if (!sortedHours.contains(value.toInt())) return const SizedBox();
                            final hour = value.toInt();
                            final ampm = hour >= 12 ? 'PM' : 'AM';
                            final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
                            return Text('$displayHour $ampm',
                                style: const TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: 1,
                          getTitlesWidget: (value, _) =>
                              Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        barWidth: 3,
                        color: AppColors.primaryDark,
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, barData) => hourlyMap.containsKey(spot.x.toInt()),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= PIE CHART: Users Role Distribution =================
class UsersRolePieChart extends StatelessWidget {
  const UsersRolePieChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'User Role Distribution',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No data available'));
                }

                int exhibitors = 0;
                int organizers = 0;

                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>?;
                  if (data == null) continue;
                  final role = data['role'] as String?;
                  if (role == 'organizer') organizers++;
                  else exhibitors++;
                }

                final total = exhibitors + organizers;
                if (total == 0) return const Center(child: Text('No users found'));

                final List<PieChartSectionData> sections = [
                  PieChartSectionData(
                    value: exhibitors.toDouble(),
                    color: AppColors.accent,
                    title:
                        '${((exhibitors / total) * 100).toStringAsFixed(1)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  PieChartSectionData(
                    value: organizers.toDouble(),
                    color: AppColors.secondary,
                    title:
                        '${((organizers / total) * 100).toStringAsFixed(1)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ];

                return PieChart(
                  PieChartData(
                    sections: sections,
                    sectionsSpace: 4,
                    centerSpaceRadius: 40,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend(AppColors.accent, 'Exhibitors'),
              const SizedBox(width: 20),
              _legend(AppColors.secondary, 'Organizers'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

/// ================= DRAWER =================
class AdminDrawer extends StatelessWidget {
  const AdminDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.primary,
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primaryDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Eventra',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Admin Panel',
                  style: TextStyle(color: AppColors.white70),
                ),
              ],
            ),
          ),
          drawerItem(context, Icons.dashboard, 'Home', const DashboardScreen()),
          drawerItem(context, Icons.event, 'Exhibition Management', const ExhibitionManagementScreen()),
          drawerItem(context, Icons.people, 'Booking Details', const BookingDetailsScreen()),
          drawerItem(context, Icons.map, 'Floor Plan', const FloorPlanScreen()),
          drawerItem(context, Icons.admin_panel_settings, 'User Management', const UserManagementScreen()),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget drawerItem(BuildContext context, IconData icon, String label, Widget page) {
    return ListTile(
      leading: Icon(icon, color: AppColors.white),
      title: Text(label, style: const TextStyle(color: AppColors.white)),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }
}
