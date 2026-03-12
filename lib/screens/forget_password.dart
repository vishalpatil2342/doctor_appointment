import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/auth/presentation/widgets/role_selector.dart'; // for UserRole enum

class ForgotPasswordScreen extends StatefulWidget {
  final UserRole role;

  const ForgotPasswordScreen({super.key, required this.role});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {

  final _emailController = TextEditingController();

  Color getRoleColor() {
    switch (widget.role) {
      case UserRole.admin:
        return const Color(0xFF0A417A);

      case UserRole.doctor:
      case UserRole.patient:
        return const Color(0xFF488C8A);
    }
  }

  Future<void> resetPassword() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password reset email sent")),
      );

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Error")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final roleColor = getRoleColor();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Forgot Password"),
        foregroundColor: roleColor,
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const SizedBox(height: 40),

            Icon(
              Icons.lock_reset,
              size: 80,
              color: roleColor,
            ),

            const SizedBox(height: 20),

            const Text(
              "Reset Password",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Enter your email to receive password reset link",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 40),

            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                hintText: "Email Address",
                prefixIcon: Icon(Icons.email, color: roleColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: roleColor,
                    width: 2.0
                  )
                )
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: roleColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: resetPassword,
              child: const Text(
                "Send Reset Link",
                style: TextStyle(fontSize: 16),
              ),
            )
          ],
        ),
      ),
    );
  }
}