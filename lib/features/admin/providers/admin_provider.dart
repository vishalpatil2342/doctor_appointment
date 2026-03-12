import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../appointments/models/appointment_model.dart';

class AppointmentDetail {
  final AppointmentModel appointment;
  final AppUser patient;
  final AppUser doctor;

  AppointmentDetail({required this.appointment, required this.patient, required this.doctor});
}

final _firestore = FirebaseFirestore.instance;

final allDoctorsProvider = StreamProvider<List<AppUser>>((ref) {
  return _firestore.collection('users').where('role', isEqualTo: 'doctor').snapshots().map(
    (snap) => snap.docs.map((doc) => AppUser.fromMap(doc.data(), doc.id)).toList()
  );
});

final allPatientsProvider = StreamProvider<List<AppUser>>((ref) {
  return _firestore.collection('users').where('role', isEqualTo: 'patient').snapshots().map(
    (snap) => snap.docs.map((doc) => AppUser.fromMap(doc.data(), doc.id)).toList()
  );
});

// NoSQL JOIN workaround using asyncMap
final allAppointmentsProvider = StreamProvider<List<AppointmentDetail>>((ref) {
  return _firestore.collection('appointments').snapshots().asyncMap((snap) async {
    List<AppointmentDetail> details = [];
    
    for (var doc in snap.docs) {
      final appt = AppointmentModel.fromFirestore(doc);
      
      // Fetch related users concurrently
      final patientFuture = _firestore.collection('users').doc(appt.patientId).get();
      final doctorFuture = _firestore.collection('users').doc(appt.doctorId).get();
      
      final results = await Future.wait([patientFuture, doctorFuture]);
      
      if (results[0].exists && results[1].exists) {
        details.add(AppointmentDetail(
          appointment: appt,
          patient: AppUser.fromMap(results[0].data() as Map<String, dynamic>, results[0].id),
          doctor: AppUser.fromMap(results[1].data() as Map<String, dynamic>, results[1].id),
        ));
      }
    }
    return details;
  });
});

class AdminRepository {
  Future<void> addDoctor({
    required String name,
    required String email,
    required String password,
    required String specialty,
  }) async {
    FirebaseApp tempApp = await Firebase.initializeApp(name: 'tempRegister', options: Firebase.app().options);
    try {
      final credential = await auth.FirebaseAuth.instanceFor(app: tempApp).createUserWithEmailAndPassword(email: email, password: password);
      
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': name,
        'email': email,
        'role': 'doctor',
        'specialty': specialty,
      });

      await logSystemActivity("Admin", "added Dr. $name ($specialty)");
    } finally {
      await tempApp.delete();
    }
  }

  Future<void> removeDoctor(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
    // Delete associated appointments
    final appts = await _firestore.collection('appointments').where('doctorId', isEqualTo: uid).get();
    for (var doc in appts.docs) {
      await doc.reference.delete();
    }
  }
}

final adminRepositoryProvider = Provider((ref) => AdminRepository());



// --- NEW DOCTOR STATS PROVIDER ---
class DoctorStats {
  final int patientCount;
  final int appointmentCount;

  DoctorStats({required this.patientCount, required this.appointmentCount});
}

// A family provider allows us to pass a specific doctorId into the query
final doctorStatsProvider = StreamProvider.family<DoctorStats, String>((ref, doctorId) {
  return _firestore.collection('appointments')
      .where('doctorId', isEqualTo: doctorId)
      .snapshots()
      .map((snap) {
        final apptCount = snap.docs.length;
        // Map the appointments to patientIds and convert to a Set to get unique patients
        final uniquePatients = snap.docs.map((doc) => doc.data()['patientId'] as String).toSet().length;
        
        return DoctorStats(patientCount: uniquePatients, appointmentCount: apptCount);
      });
});


// --- RECENT ACTIVITY LOGGING ---

class ActivityModel {
  final String id;
  final String name;
  final String action;
  final DateTime timestamp;

  ActivityModel({required this.id, required this.name, required this.action, required this.timestamp});

  factory ActivityModel.fromMap(Map<String, dynamic> data, String id) {
    return ActivityModel(
      id: id,
      name: data['name'] ?? 'Unknown',
      action: data['action'] ?? '',
      // Fallback to now if the server timestamp is pending
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

// Global helper to instantly log an activity to Firestore
Future<void> logSystemActivity(String name, String action) async {
  await FirebaseFirestore.instance.collection('activities').add({
    'name': name,
    'action': action,
    'timestamp': FieldValue.serverTimestamp(),
  });
}

// Provider to fetch the latest 5 activities for the dashboard
final recentActivitiesProvider = StreamProvider<List<ActivityModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('activities')
      .orderBy('timestamp', descending: true)
      .limit(5)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => ActivityModel.fromMap(doc.data(), doc.id)).toList());
});