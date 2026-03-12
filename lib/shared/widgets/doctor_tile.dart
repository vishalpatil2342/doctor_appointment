import 'package:flutter/material.dart';

class DoctorTile extends StatelessWidget {
  final String name;
  final String specialty;
  final String patients;
  final String appointments;
  final String status;
  final VoidCallback? onEdit;     // ADDED
  final VoidCallback? onRemove;

  const DoctorTile({
    super.key,
    required this.name,
    required this.specialty,
    required this.patients,
    required this.appointments,
    required this.status,
    this.onEdit,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(specialty)
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: status == "Active"
                      ? Colors.green
                      : Colors.orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: Colors.white),
                ),
              )
            ],
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("$patients Patients | $appointments Appointments"),
              Row(
                children: [
                  TextButton(onPressed: () {}, child: const Text("Edit")),
                  TextButton(onPressed: () {}, child: const Text("Remove")),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}