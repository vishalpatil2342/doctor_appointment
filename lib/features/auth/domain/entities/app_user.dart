import 'package:doctor_booking_app/features/auth/presentation/widgets/role_selector.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final String? specialty;

  AppUser({
    required this.uid, 
    required this.email, 
    required this.name, 
    required this.role,
    this.specialty,
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: UserRole.values.firstWhere((e) => e.name == data['role'], orElse: () => UserRole.patient),
      specialty: data['specialty'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role.name,
      'specialty': specialty,
    };
  }
}