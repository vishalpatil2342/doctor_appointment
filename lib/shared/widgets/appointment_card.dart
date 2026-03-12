import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final Map<String, String> appointment;
  final Color statusColor;

  const AppointmentCard({
    super.key, 
    required this.appointment, 
    required this.statusColor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text("${appointment["date"]} • ${appointment["time"]}"),
                ],
              ),
              _buildStatusBadge(),
            ],
          ),
          const Divider(height: 24),
          _buildUserDetailRow(),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        appointment["status"]!,
        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildUserDetailRow() {
    return Row(
      children: [
        CircleAvatar(backgroundColor: Colors.blue.shade50, child: const Icon(Icons.person)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(appointment["patientName"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text("With ${appointment["doctorName"]}", style: const TextStyle(fontSize: 13)),
          ],
        ),
      ],
    );
  }
}