import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'colors.dart';
import 'organizer_home_screen.dart';
import 'manage_exhibitions.dart';
import 'review_applications.dart';
import '../auth/login_screen.dart'; 

class OrganizerScaffold extends StatelessWidget {
  final String title;
  final Widget body;

  const OrganizerScaffold({
    super.key,
    required this.title,
    required this.body,
  });

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // 🚫 BLOCK BACK NAVIGATION
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: backgroundColor,

        /// ===== APP BAR =====
        appBar: AppBar(
          backgroundColor: primaryColor,
          automaticallyImplyLeading: true, // ✅ show hamburger for drawer
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        /// ===== DRAWER =====
        drawer: Drawer(
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// ----- HEADER -----
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
                  color: primaryColor,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        'Organizer',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                /// ----- MENU ITEMS -----
                _drawerItem(
                  context,
                  icon: Icons.home,
                  title: 'Home',
                  page: const OrganizerDashboard(),
                ),
                _drawerItem(
                  context,
                  icon: Icons.event,
                  title: 'Manage Exhibitions',
                  page: const ManageExhibitionsPage(),
                ),
                _drawerItem(
                  context,
                  icon: Icons.assignment,
                  title: 'Review Applications',
                  page: const ReviewApplicationsPage(),
                ),

                const Spacer(),
                const Divider(),

                /// ----- LOGOUT (FIXED) -----
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Navigator.pop(context); // close drawer first

                    await Future.delayed(
                        const Duration(milliseconds: 300));

                    await _handleLogout(context);
                  },
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        /// ===== BODY =====
        body: body,
      ),
    );
  }

  /// =========================
  /// DRAWER ITEM
  /// =========================
  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon, color: primaryColor),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }
}
