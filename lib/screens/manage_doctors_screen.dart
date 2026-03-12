import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/widgets/doctor_tile.dart';
import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';

class ManageDoctorsScreen extends ConsumerWidget {
  const ManageDoctorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider that fetches doctors from the Drift DB
    final doctorsAsync = ref.watch(allDoctorsProvider);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Text(
              "Manage Doctors",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFffffff),
              ),
            ),
          ),

          /// DOCTOR LIST
          Expanded(
            child: doctorsAsync.when(
              data: (doctors) {
                if (doctors.isEmpty) {
                  return const Center(child: Text("No doctors registered yet.", style: TextStyle(color: Color(0xFFffffff),),));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    // FIX: Wrap in a Consumer to listen to this specific doctor's stats
                    return Consumer(
                      builder: (context, ref, child) {
                        final statsAsync = ref.watch(doctorStatsProvider(doctor.uid));
                        
                        // Extract stats with a loading fallback ("...")
                        final patientCount = statsAsync.maybeWhen(
                          data: (stats) => stats.patientCount.toString(),
                          orElse: () => "...",
                        );
                        final apptCount = statsAsync.maybeWhen(
                          data: (stats) => stats.appointmentCount.toString(),
                          orElse: () => "...",
                        );

                        return DoctorTile(
                          name: "Dr. ${doctor.name}",
                          specialty: doctor.specialty ?? "General Physician",
                          patients: patientCount, // Real dynamic count
                          appointments: apptCount, // Real dynamic count
                          status: "Active",
                          onRemove: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Remove Doctor?"),
                                content: Text("Are you sure you want to remove Dr. ${doctor.name}? This will also cancel their appointments."),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true), 
                                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                                    child: const Text("Remove")
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await ref.read(adminRepositoryProvider).removeDoctor(doctor.uid);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Doctor removed successfully.")));
                              }
                            }
                          },
                        );
                      },
                    ); 
                  }   
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }
}