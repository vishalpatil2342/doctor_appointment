import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';
import 'package:flutter/material.dart';

class RecentActivityCard extends StatelessWidget {
  final List<ActivityModel> activities;

  const RecentActivityCard({super.key, required this.activities});

  String _timeAgo(DateTime date) {
    Duration diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return "${diff.inDays}d ago";
    if (diff.inHours > 0) return "${diff.inHours}h ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m ago";
    return "just now";
  }

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: const Center(child: Text("No recent activities.")),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(activities.length, (index) {
          final activity = activities[index];
          final isFirst = index == 0;
          final isLast = index == activities.length - 1;

          return Column(
            children: [
              _buildActivityItem(
                name: activity.name,
                action: activity.action,
                time: _timeAgo(activity.timestamp),
                isFirst: isFirst,
                isLast: isLast,
              ),
              if (!isLast) _buildDivider(),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildActivityItem({
    required String name,
    required String action,
    required String time,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(16) : Radius.zero,
          bottom: isLast ? const Radius.circular(16) : Radius.zero,
        ),
      ),
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade50,
        child: const Icon(Icons.history, color: Colors.blue),
      ),
      title: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 14.5, color: Color(0xFF2C3E50)),
          children: [
            TextSpan(text: name, style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: " $action"),
          ],
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(time, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _buildDivider() => Divider(height: 1, thickness: 1, color: Colors.grey.shade100);
}