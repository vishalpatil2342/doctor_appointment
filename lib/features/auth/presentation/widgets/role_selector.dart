


// --- ENUM FOR ROLES ---
import 'package:flutter/material.dart';

enum UserRole { admin, doctor, patient }

// --- REUSABLE ROLE SELECTOR WIDGET ---
class RoleSelector extends StatelessWidget {
  final UserRole selectedRole;
  final Function(UserRole) onRoleSelected;

  const RoleSelector({
    Key? key,
    required this.selectedRole,
    required this.onRoleSelected,
  }) : super(key: key);

  Color getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.blue;

      case UserRole.doctor:
      case UserRole.patient:
        return Colors.green;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildRoleCard(UserRole.patient, Icons.person, 'Patient'),
        _buildRoleCard(UserRole.doctor, Icons.medical_services, 'Doctor'),
        _buildRoleCard(UserRole.admin, Icons.admin_panel_settings, 'Admin'),
      ],
    );
  }

  Widget _buildRoleCard(UserRole role, IconData icon, String title) {
    final isSelected = selectedRole == role;
    final activeColor = getRoleColor(role);

    return GestureDetector(
      onTap: () => onRoleSelected(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.15) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: isSelected ? activeColor : Colors.grey,
                size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? activeColor : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}