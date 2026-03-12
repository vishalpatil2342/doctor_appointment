import 'package:doctor_booking_app/features/auth/domain/entities/app_user.dart';
import 'package:doctor_booking_app/features/auth/presentation/screens/phone_auth_screen.dart';
import 'package:doctor_booking_app/helpers/navigation_helper.dart';
import 'package:doctor_booking_app/screens/forget_password.dart';
import 'package:doctor_booking_app/features/auth/presentation/screens/register_screen.dart';
import 'package:doctor_booking_app/shared/widgets/custom_text_field.dart';
import 'package:doctor_booking_app/features/auth/presentation/widgets/role_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {

  UserRole _selectedRole = UserRole.patient;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Color getThemeColor() {
    switch (_selectedRole) {
      case UserRole.admin:
        return const Color(0xFF0A417A);

      case UserRole.doctor:
      case UserRole.patient:
        return const Color(0xFF488C8A);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = getThemeColor();
    final authState = ref.watch(authNotifierProvider);  

    ref.listen<AsyncValue<AppUser?>>(authNotifierProvider, (previous, next) {
    next.when(
      data: (user){
        if (user != null && ModalRoute.of(context)?.isCurrent == true) {
            NavigationHelper.openDashboard(context, user.role, user.name);
          } 
      },
      error: (error, stackTrace) {  
          if (ModalRoute.of(context)?.isCurrent == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.toString().replaceAll("Exception: ", ""))),
            );
          }
        },
      loading: () {}
    );
  });

    

    return Scaffold(
      body: SafeArea(
        // FIX: Removed the authState.when wrapper from here so the form never disappears
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.health_and_safety, size: 80, color: themeColor),
              const SizedBox(height: 24),
              Text(
                'Welcome',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please sign in to continue',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.titleLarge?.color),
              ),
              const SizedBox(height: 32),
              Text(
                'Select Your Role',
                style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.titleLarge?.color),
              ),
              const SizedBox(height: 12),
              RoleSelector(
                selectedRole: _selectedRole,
                onRoleSelected: (role) {
                  setState(() {
                    _selectedRole = role;
                  });
                },
              ),
              const SizedBox(height: 32),
              CustomTextField(
                hintText: 'Email Address',
                icon: Icons.email_outlined,
                controller: _emailController,
                roleColor: themeColor,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                hintText: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
                controller: _passwordController,
                roleColor: themeColor,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ForgotPasswordScreen(role: _selectedRole),
                      ),
                    );
                  }, 
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(color: themeColor),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: themeColor),
                onPressed: authState.isLoading ? null : () {
                  ref.read(authNotifierProvider.notifier).login(
                      _emailController.text.trim(),
                      _passwordController.text.trim(),
                      _selectedRole
                  );
                },
                // FIX: Apply the loading spinner ONLY to the button
                child: authState.isLoading
                    ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                )
                    : const Text('Login'),
              ),
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Don\'t have an account?',
                    style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Register',
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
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
  }
}
