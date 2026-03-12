import 'package:doctor_booking_app/features/auth/domain/entities/app_user.dart';
import 'package:doctor_booking_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:doctor_booking_app/helpers/navigation_helper.dart';
import 'package:doctor_booking_app/shared/widgets/custom_text_field.dart';
import 'package:doctor_booking_app/features/auth/presentation/widgets/role_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';




class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  UserRole _selectedRole = UserRole.patient;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final List<String> _specialties = [
  'Cardiologist',
  'Dermatologist',
  'Pediatrician',
  'Neurologist',
  'General Physician'
  ];

  String _selectedSpecialty = 'General Physician';

  Color getRoleColor() {
    switch (_selectedRole) {
      case UserRole.admin:
        return const Color(0xFF0A417A);

      case UserRole.doctor: 
      case UserRole.patient:
        return const Color(0xFF488C8A);
    }
  }

  void handleRegister() async {
    final isNameRequired = _selectedRole != UserRole.admin;
      
    if ((isNameRequired && nameController.text.isEmpty) ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill all required fields")),
        );
      return;
    }


      final name = isNameRequired ? nameController.text.trim() : "Admin User";

      final specialization = (_selectedRole == UserRole.doctor) ? _selectedSpecialty : null;
    
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

       // Call the repository via Riverpod. Navigation is now handled by ref.listen!
        await ref.read(authNotifierProvider.notifier).signUp(
          email, 
          password, 
          name, 
          _selectedRole,
          specialty: specialization
        );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = getRoleColor();
    final authState = ref.watch(authNotifierProvider);

    // FIX: Add listener to handle navigation cleanly without clashing with LoginScreen
    ref.listen<AsyncValue<AppUser?>>(authNotifierProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null && ModalRoute.of(context)?.isCurrent == true) {
            String roleName = _selectedRole.name[0].toUpperCase() + _selectedRole.name.substring(1);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("$roleName Registered Successfully")),
            );
            NavigationHelper.openDashboard(context, user.role, user.name);
          }
        },
        error: (error, stack) {
          if (ModalRoute.of(context)?.isCurrent == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error.toString().replaceAll("Exception: ", "")),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        loading: () {},
      );
    });



    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: roleColor),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Create Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Join us to get started',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),

                const Text('I am registering as a:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                RoleSelector(
                  selectedRole: _selectedRole,
                  onRoleSelected: (role) {
                    setState(() { _selectedRole = role; });
                  },
                ),

                const SizedBox(height: 16),
                if (_selectedRole != UserRole.admin) ...[
                  CustomTextField(
                    hintText: 'Full Name',
                    icon: Icons.person_outline,
                    controller: nameController,
                    roleColor: roleColor,
                  ),
                ],
                const SizedBox(height: 16),
                if (_selectedRole == UserRole.doctor) ...[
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
                const SizedBox(height: 16),
                ],
                
                  CustomTextField(
                    hintText: 'Email Address',
                    icon: Icons.email_outlined,
                    controller: emailController,
                    roleColor: roleColor,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    hintText: 'Password',
                    icon: Icons.lock_outline,
                    isPassword: true,
                    controller: passwordController,
                    roleColor: roleColor,
                  ),
                const SizedBox(height: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: roleColor,
                  ),
                  onPressed: authState.isLoading ? null : handleRegister,
                  child: authState.isLoading 
                  ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                     : const Text('Register', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?', style: TextStyle(color: Colors.grey.shade600)),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text('Login', style: TextStyle(color: roleColor, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}