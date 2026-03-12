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
                              builder: (context) => Dialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.warning_amber_rounded, 
                                          size: 40, color: Colors.red.shade600),
                                      ),
                                      const SizedBox(height: 20),
                                      const Text(
                                        "Remove Doctor?",
                                        style: TextStyle(
                                          fontSize: 22, 
                                          fontWeight: FontWeight.bold, 
                                          color: Color(0xFF2C3E50)
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        "Are you sure you want to remove Dr. ${doctor.name}? This action will cancel all their upcoming appointments.",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.grey.shade600, 
                                          fontSize: 15, 
                                          height: 1.4
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              style: TextButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(15)
                                                ),
                                              ),
                                              child: Text(
                                                "Cancel", 
                                                style: TextStyle(
                                                  color: Colors.grey.shade700, 
                                                  fontWeight: FontWeight.bold
                                                )
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red.shade600,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(15)
                                                ),
                                              ),
                                              child: const Text(
                                                "Remove", 
                                                style: TextStyle(fontWeight: FontWeight.bold)
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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