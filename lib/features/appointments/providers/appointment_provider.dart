import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../models/appointment_model.dart';

final _firestore = FirebaseFirestore.instance;

class PatientAppointmentDetail {
  final AppointmentModel appointment;
  final AppUser doctor;
  PatientAppointmentDetail(this.appointment, this.doctor);
}

final patientAppointmentsProvider = StreamProvider<List<PatientAppointmentDetail>>((ref) {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) return Stream.value([]);

  return _firestore.collection('appointments')
      .where('patientId', isEqualTo: user.uid)
      .snapshots()
      .asyncMap((snap) async {
        List<PatientAppointmentDetail> details = [];
        for (var doc in snap.docs) {
          final appt = AppointmentModel.fromFirestore(doc);
          final doctorDoc = await _firestore.collection('users').doc(appt.doctorId).get();
          if (doctorDoc.exists) {
            details.add(PatientAppointmentDetail(appt, AppUser.fromMap(doctorDoc.data()!, doctorDoc.id)));
          }
        }
        return details;
  });
});

class AppointmentRepository {
  Future<void> bookAppointment({required String patientId, required String doctorId, required DateTime date}) async {
    await _firestore.collection('appointments').add({
      'patientId': patientId,
      'doctorId': doctorId,
      'date': Timestamp.fromDate(date),
      'status': 'Upcoming',
    });

    // ADD THIS LINE (Optional: Fetch patient name for better logs, but simple text works for now)
    await logSystemActivity("Patient", "booked a new appointment");
  }

  Future<void> updateAppointmentStatus(String appointmentId, String newStatus) async {
    await _firestore.collection('appointments').doc(appointmentId).update({'status': newStatus});
  }
}

final appointmentRepositoryProvider = Provider((ref) => AppointmentRepository());