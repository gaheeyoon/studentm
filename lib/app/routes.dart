import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studentm/providers/auth_provider.dart';
import 'package:studentm/presentation/auth/login_page.dart';
import 'package:studentm/presentation/auth/splash_page.dart';
import 'package:studentm/presentation/admin/admin_dashboard.dart';
import 'package:studentm/presentation/student/student_home.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final profileState = ref.watch(profileProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      final isSplashScreen = state.matchedLocation == '/';

      if (authState.isLoading || profileState.isLoading) return null;

      final session = authState.value;
      final profile = profileState.value;

      if (session == null) {
        return loggingIn ? null : '/login';
      }

      if (profile == null) {
        // Handle case where session exists but profile doesn't (error or sync lag)
        return loggingIn ? null : '/login';
      }

      if (loggingIn || isSplashScreen) {
        final role = profile['role'];
        return role == 'admin' ? '/admin' : '/student';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/student',
        builder: (context, state) => const StudentHomePage(),
      ),
    ],
  );
});
