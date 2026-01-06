import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/admin/dashboard_screen.dart';
import 'screens/admin/exhibition_management_screen.dart';
import 'screens/admin/floor_plan_screen.dart';
import 'screens/admin/user_management_screen.dart';
import 'screens/organizer/organizer_home_screen.dart';
import 'screens/exhibitor/exhibitor_home_screen.dart';
import 'screens/guest/guest_home_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final User? user = ref.watch(authProvider);
  final userModel = ref.watch(userProvider);

  return GoRouter(
    initialLocation: '/login',

    redirect: (context, state) {
      final currentPath = state.uri.toString();
      final isLoggedIn = user != null;

      // ===== BELUM LOGIN =====
      if (!isLoggedIn) {
        if (currentPath == '/login' || currentPath == '/signup') {
          return null;
        }
        return '/login';
      }

      // ===== DAH LOGIN TAPI USER DATA BELUM LOAD =====
      if (userModel == null) {
        return null; // tunggu Firestore fetch
      }

      // ===== ROLE-BASED REDIRECT =====
      switch (userModel.role) {
        case 'admin':
          return currentPath.startsWith('/admin')
              ? null
              : '/admin/dashboard';

        case 'organizer':
          return currentPath == '/organizer'
              ? null
              : '/organizer';

        case 'exhibitor':
          return currentPath == '/exhibitor'
              ? null
              : '/exhibitor';

        default:
          return '/guest';
      }
    },

    routes: [
      // === AUTH ===
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const RegisterPage(),
      ),

      // === ADMIN ===
      GoRoute(
        path: '/admin/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/admin/exhibitions',
        builder: (context, state) => const ExhibitionManagementScreen(),
      ),
      GoRoute(
        path: '/admin/floorplan',
        builder: (context, state) => const FloorPlanScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const UserManagementScreen(),
      ),

      // === ORGANIZER ===
      GoRoute(
        path: '/organizer',
        builder: (context, state) => const OrganizerDashboard(),
      ),

      // === EXHIBITOR ===
      GoRoute(
        path: '/exhibitor',
        builder: (context, state) => const ExhibitorHomePage(),
      ),

      // === GUEST ===
      GoRoute(
        path: '/guest',
        builder: (context, state) => const IndexPage(),
      ),
    ],
  );
});
