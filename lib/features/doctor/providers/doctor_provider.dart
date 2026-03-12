import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../appointments/models/appointment_model.dart';

final _firestore = FirebaseFirestore.instance;

class DoctorAppointmentDetail {
  final AppointmentModel appointment;
  final AppUser patient;
  DoctorAppointmentDetail(this.appointment, this.patient);
}

final doctorAppointmentsProvider = StreamProvider<List<DoctorAppointmentDetail>>((ref) {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) return Stream.value([]);

  return _firestore.collection('appointments')
      .where('doctorId', isEqualTo: user.uid)
      .snapshots()
      .asyncMap((snap) async {
        List<DoctorAppointmentDetail> details = [];
        for (var doc in snap.docs) {
          final appt = AppointmentModel.fromFirestore(doc);
          final patientDoc = await _firestore.collection('users').doc(appt.patientId).get();
          if (patientDoc.exists) {
            details.add(DoctorAppointmentDetail(appt, AppUser.fromMap(patientDoc.data()!, patientDoc.id)));
          }
        }
        return details;
  });
});

final doctorPatientsProvider = StreamProvider<List<AppUser>>((ref) {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) return Stream.value([]);

  // Fetch appointments to figure out who the unique patients are
  return _firestore.collection('appointments')
      .where('doctorId', isEqualTo: user.uid)
      .snapshots()
      .asyncMap((snap) async {
        final patientIds = snap.docs.map((d) => d.data()['patientId'] as String).toSet().toList();
        
        if (patientIds.isEmpty) return [];

        // Firestore 'whereIn' limits to 10 at a time, but for a basic directory this is fine
        final patientsSnap = await _firestore.collection('users').where(FieldPath.documentId, whereIn: patientIds.take(10).toList()).get();
        return patientsSnap.docs.map((doc) => AppUser.fromMap(doc.data(), doc.id)).toList();
  });
});