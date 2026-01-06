import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../widgets/app_header.dart';
import '../../widgets/eventra_logo.dart';
import '../../sessions/user_session.dart';

// Exhibitor
import '../exhibitor/exhibitor_home_screen.dart';

// Organizer
import '../organizer/organizer_home_screen.dart';

// Admin
import '../admin/dashboard_screen.dart';

// Auth
import 'signup_screen.dart';

enum LoginRole { exhibitor, organizer, admin }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  LoginRole selectedRole = LoginRole.exhibitor;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final List<String> adminEmails = [
    'admin123@gmail.com',
  ];

  Widget inputField(String label, TextEditingController controller,
      {bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: label,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget roleButton(String label, LoginRole role) {
    final bool isSelected = selectedRole == role;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedRole = role;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? Colors.black : Colors.transparent,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> handleLogin(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    try {
      // 1️⃣ Login with Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;

      String userRole = '';

      // Admin login
      if (adminEmails.contains(email) && selectedRole == LoginRole.admin) {
        userRole = 'admin';
      } else {
        // Fetch from Firestore
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (!doc.exists) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User data not found in database')),
          );
          return;
        }
        final data = doc.data()!;
        userRole = data['role'] as String;
      }

      // Check selectedRole vs userRole
      if ((selectedRole == LoginRole.exhibitor && userRole != 'exhibitor') ||
          (selectedRole == LoginRole.organizer && userRole != 'organizer') ||
          (selectedRole == LoginRole.admin && userRole != 'admin')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected role does not match account role')),
        );
        return;
      }

      // Set UserSession
      UserSession.userId = uid;
      UserSession.userEmail = email;
      UserSession.userRole = userRole;
      UserSession.hasRegistered = true;

      switch (userRole) {
        case 'exhibitor':
          UserSession.isExhibitorLoggedIn = true;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ExhibitorHomePage()),
          );
          break;
        case 'organizer':
          UserSession.isOrganizerLoggedIn = true;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OrganizerDashboard()),
          );
          break;
        case 'admin':
          UserSession.isAdminLoggedIn = true;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
          );
          break;
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${e.message}')),
      );
    }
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
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const EventraLogo(),
                  const SizedBox(height: 12),
                  const Text(
                    'Eventra',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome Back',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Login to manage your exhibitions'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Login As',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            roleButton('Exhibitor', LoginRole.exhibitor),
                            const SizedBox(width: 10),
                            roleButton('Organizer', LoginRole.organizer),
                            const SizedBox(width: 10),
                            roleButton('Admin', LoginRole.admin),
                          ],
                        ),
                        const SizedBox(height: 16),
                        inputField('Email Address', emailController),
                        inputField('Password', passwordController, isPassword: true),
                        Row(
                          children: const [
                            Checkbox(value: false, onChanged: null),
                            Text('Remember me'),
                            Spacer(),
                            Text(
                              'Forgot Password ?',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () => handleLogin(context),
                            child: const Text('Login'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (selectedRole != LoginRole.admin)
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                "Don't have an account? Register Here",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
