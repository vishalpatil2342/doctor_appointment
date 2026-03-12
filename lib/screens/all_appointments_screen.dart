import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';
import 'package:doctor_booking_app/shared/widgets/appointment_card.dart';
import 'package:doctor_booking_app/shared/widgets/visit_filter_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AllAppointmentsScreen extends ConsumerStatefulWidget {
  const AllAppointmentsScreen({super.key});

  @override
  ConsumerState<AllAppointmentsScreen> createState() => _AllAppointmentsScreenState();
}

class _AllAppointmentsScreenState extends ConsumerState<AllAppointmentsScreen> {
  String _selectedFilter = "All";
  final List<String> _filters = ["All", "Upcoming", "Completed", "Cancelled"];

  Color _getStatusColor(String status) {
    switch (status) {
      case "Upcoming": return Colors.blue;
      case "Completed": return Colors.green;
      case "Cancelled": return Colors.red;
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Using actual Riverpod stream instead of local dummy data
    final appointmentsAsync = ref.watch(allAppointmentsProvider);

    return Column(
      children: [
        // White Top Header Container
        Container(
          color: Colors.white,
          width: double.infinity,
          padding: const EdgeInsets.only(bottom: 20),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    "All Appointments",
                    style: TextStyle(
                      fontSize: 26, 
                      fontWeight: FontWeight.bold, 
                      color: Color(0xFF0A417A) // Admin Blue
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                VisitFilterBar(
                  filters: _filters,
                  selectedFilter: _selectedFilter,
                  onFilterSelected: (newFilter) => setState(() => _selectedFilter = newFilter),
                  activeColor: const Color(0xFF0A417A),
                ),
              ],
            ),
          ),
        ),
        
        // Appointments List Area
        Expanded(
          child: appointmentsAsync.when(
            data: (appointments) {
              // Filter the live data
              final filtered = _selectedFilter == "All"
                  ? appointments
                  : appointments.where((a) => a.appointment.status == _selectedFilter).toList();

              if (filtered.isEmpty) {
                return const Center(
                  child: Text(
                    "No appointments found.", 
                    style: TextStyle(color: Colors.white70, fontSize: 16)
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final detail = filtered[index];
                  
                  // Map real DB objects to the expected format for your AppointmentCard widget
                  final apptMap = {
                    "patientName": detail.patient.name,
                    "doctorName": "Dr. ${detail.doctor.name}",
                    "date": "${detail.appointment.date.day}/${detail.appointment.date.month}/${detail.appointment.date.year}",
                    "time": "${detail.appointment.date.hour}:${detail.appointment.date.minute.toString().padLeft(2, '0')}",
                    "status": detail.appointment.status,
                  };

                  return AppointmentCard(
                    appointment: apptMap,
                    statusColor: _getStatusColor(detail.appointment.status),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
            error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.white))),
          ),
        ),
      ],
    );
  }
}