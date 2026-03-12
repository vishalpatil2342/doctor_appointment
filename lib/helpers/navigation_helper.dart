// lib/helpers/navigation_helper.dart

import 'package:doctor_booking_app/features/admin/admin_dashboard.dart';
import 'package:doctor_booking_app/features/auth/presentation/widgets/role_selector.dart';
import 'package:doctor_booking_app/features/doctor/doctor_dashboard.dart';
import 'package:doctor_booking_app/features/appointments/patient_dashboard.dart';
import 'package:flutter/material.dart';

class NavigationHelper {
  static void openDashboard(
    BuildContext context,
    UserRole role,
    String name,
  ) {
    Widget destination;

    if (role == UserRole.admin) {
      destination = const AdminDashboard();
    } else if (role == UserRole.doctor) {
      destination = const DoctorDashboard();
    } else {
      destination = PatientDashboard(patientName: name);
    }

    // Use pushAndRemoveUntil to clear the entire navigation stack
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => destination),
      (route) => false, // This condition removes all previous routes
    );
  }
}