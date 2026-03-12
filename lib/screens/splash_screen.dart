import 'package:doctor_booking_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:doctor_booking_app/features/auth/presentation/screens/login_screen.dart';
import 'package:doctor_booking_app/helpers/navigation_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _handleNavigation();
  }

  void _handleNavigation() {
    // We use a small delay for branding/logo visibility
    Timer(const Duration(seconds: 3), () async {
      // 1. Read the current auth state from our provider
      final authState = ref.read(authStateProvider);

      authState.when(
        data: (user) {
          if (user != null) {
            // 2. If user exists, use NavigationHelper to go to the correct dashboard
            NavigationHelper.openDashboard(
              context,
              user.role,
              user.name,
            );
          } else {
            // 3. If no user, go to LoginScreen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          }
        },
        // Fallback for errors or loading states during splash
        loading: () => _retryNavigation(),
        error: (err, stack) => _navigateToLogin(),
      );
    });
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _retryNavigation() {
    // If still loading, wait another second and check again
    Future.delayed(const Duration(seconds: 1), _handleNavigation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset(
          "assets/images/splash_logo.png",
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}