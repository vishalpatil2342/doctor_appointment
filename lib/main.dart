import 'package:doctor_booking_app/providers/settings_provider.dart';
import 'package:doctor_booking_app/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize SharedPreferences before the app starts
  final prefs = await SharedPreferences.getInstance();


  runApp(ProviderScope(
    overrides: [
        // Inject the initialized SharedPreferences into our Riverpod tree
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    child: HealthcareApp()
    )
  );
}

class HealthcareApp extends ConsumerWidget {
  const HealthcareApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light, // Force light mode
      theme: ThemeData(
        primaryColor: const Color(0xFF488C8A), // Your new theme color
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF488C8A),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// Admin → Manage Doctors
// Doctor → View Appointments
// Patient → Book Appointment



