import 'package:doctor_booking_app/features/auth/domain/entities/app_user.dart';
import 'package:doctor_booking_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:doctor_booking_app/features/auth/presentation/widgets/role_selector.dart';
import 'package:doctor_booking_app/helpers/navigation_helper.dart';
import 'package:doctor_booking_app/shared/widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  UserRole _selectedRole = UserRole.patient;
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController(); // Needed if it's a new user
  final _otpController = TextEditingController();

  String _verificationId = "";
  bool _otpSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Color getThemeColor() {
    switch (_selectedRole) {
      case UserRole.admin: return const Color(0xFF0A417A);
      case UserRole.doctor:
      case UserRole.patient: return const Color(0xFF488C8A);
    }
  }

  // STEP 1: Request OTP from Firebase
  Future<void> _verifyPhone() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a phone number")));
      return;
    }

    setState(() => _isLoading = true);

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: _phoneController.text.trim(),
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-resolution (rare on iOS, common on Android)
        _submitOtp(autoCredential: credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Verification failed")));
      },
      codeSent: (String verId, int? resendToken) {
        setState(() {
          _verificationId = verId;
          _otpSent = true;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("OTP Sent!")));
      },
      codeAutoRetrievalTimeout: (String verId) {
        _verificationId = verId;
      },
    );
  }

  // STEP 2: Submit OTP to Riverpod Provider
  Future<void> _submitOtp({PhoneAuthCredential? autoCredential}) async {
    if (_otpController.text.isEmpty && autoCredential == null) return;

    // Send to our Riverpod Provider so it handles Firestore creation and global state
    await ref.read(authNotifierProvider.notifier).loginWithPhone(
      verificationId: _verificationId,
      smsCode: _otpController.text.trim(),
      role: _selectedRole,
      name: _nameController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = getThemeColor();
    final authState = ref.watch(authNotifierProvider);

    // Listen for successful login/registration
    ref.listen<AsyncValue<AppUser?>>(authNotifierProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null && ModalRoute.of(context)?.isCurrent == true) {
            NavigationHelper.openDashboard(context, user.role, user.name);
          }
        },
        error: (error, stack) {
          if (ModalRoute.of(context)?.isCurrent == true) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceAll("Exception: ", ""))));
          }
        },
        loading: () {},
      );
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: themeColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.phone_android, size: 80, color: themeColor),
              const SizedBox(height: 24),
              Text(
                'Phone Login',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color,),
              ),
              const SizedBox(height: 8),
              Text(
                _otpSent ? 'Enter the OTP sent to your phone' : 'Enter your details to receive an OTP',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.titleLarge?.color,),
              ),
              const SizedBox(height: 32),

              if (!_otpSent) ...[
                const Text('Select Your Role', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                RoleSelector(
                  selectedRole: _selectedRole,
                  onRoleSelected: (role) => setState(() => _selectedRole = role),
                ),
                const SizedBox(height: 24),
                
                CustomTextField(
                  hintText: 'Full Name (For new users)',
                  icon: Icons.person_outline,
                  controller: _nameController,
                  roleColor: themeColor,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  hintText: 'Phone Number (e.g., +1234567890)',
                  icon: Icons.phone,
                  controller: _phoneController,
                  roleColor: themeColor,
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: themeColor),
                  onPressed: _isLoading ? null : _verifyPhone,
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Send OTP'),
                ),
              ] else ...[
                CustomTextField(
                  hintText: 'Enter 6-digit OTP',
                  icon: Icons.lock_outline,
                  controller: _otpController,
                  roleColor: themeColor,
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: themeColor),
                  onPressed: authState.isLoading ? null : _submitOtp,
                  child: authState.isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Verify & Login'),
                ),
                TextButton(
                  onPressed: () => setState(() => _otpSent = false),
                  child: Text("Change Phone Number", style: TextStyle(color: themeColor)),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}