import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';
import 'package:doctor_booking_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/widgets/custom_text_field.dart';

class AddDoctorScreen extends ConsumerStatefulWidget {
  const AddDoctorScreen({super.key});

  @override 
  ConsumerState<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends ConsumerState<AddDoctorScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _selectedSpecialty = 'Cardiologist';
  final List<String> _specialties = [
    'Cardiologist',
    'Dermatologist',
    'Pediatrician',
    'Neurologist',
    'Orthopedic',
    'General Physician'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveDoctor() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in required fields")),
      );
      return;
    }

    try {
      // 3. Call the admin repository to save the doctor to the database
      await ref.read(adminRepositoryProvider).addDoctor(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        specialty: _selectedSpecialty,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Doctor Registered Successfully")),
      );

      // 4. Invalidate the doctors list provider so the 'Manage Doctors' screen refreshes
      ref.invalidate(allDoctorsProvider);

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving doctor: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const adminColor = Colors.blue; // Matches your Admin theme

    return Scaffold(
      appBar: AppBar(
        title: const Text("Register New Doctor"),
        backgroundColor: adminColor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Doctor Details",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Fill in the credentials to onboard a new doctor.",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                hintText: 'Full Name (e.g., Dr. Jane Doe)',
                icon: Icons.person_outline,
                controller: _nameController,
                roleColor: adminColor,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: 'Email Address',
                icon: Icons.email_outlined,
                controller: _emailController,
                roleColor: adminColor,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: 'Temporary Password',
                icon: Icons.lock_outline,
                isPassword: true,
                controller: _passwordController,
                roleColor: adminColor,
              ),
              const SizedBox(height: 16),

              // Specialty Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSpecialty,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    items: _specialties.map((String specialty) {
                      return DropdownMenuItem<String>(
                        value: specialty,
                        child: Row(
                          children: [
                            const Icon(Icons.medical_services_outlined, color: Colors.grey, size: 20),
                            const SizedBox(width: 12),
                            Text(specialty),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedSpecialty = newValue;
                        });
                      }
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 32),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: adminColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saveDoctor,
                child: const Text(
                  'Register Doctor',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}