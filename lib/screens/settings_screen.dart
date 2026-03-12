import 'package:doctor_booking_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:doctor_booking_app/features/auth/presentation/screens/login_screen.dart';
import 'package:doctor_booking_app/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'security_privacy_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authNotifierProvider).value;
    final adminName = currentUser?.name ?? "Admin User";
    final adminEmail = currentUser?.email ?? "admin@healthcare.com";

    final settings = ref.watch(settingsProvider);
    final isNotificationsEnabled = settings['notifications'] ?? true;

    // Using Scaffold here forces the background to be white, 
    // overriding the deep blue color from the Admin Dashboard body.
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Text(
                  "Settings",
                  style: TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.bold, 
                    color: Colors.black // Black text
                  ),
                ),
              ),

              /// PROFILE CARD
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white, // White background for the card
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300), // Border for visibility
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFF0A417A).withOpacity(0.1),
                      child: const Icon(Icons.person, size: 35, color: Color(0xFF0A417A)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            adminName,
                            style: const TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.black // Black text
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            adminEmail,
                            style: TextStyle(
                              fontSize: 14, 
                              color: Colors.grey.shade700 // Dark grey text
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// SETTINGS SECTIONS
              _buildSectionHeader("App Preferences"),
              _buildSettingsCard(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined, color: Color(0xFF0A417A)),
                    title: const Text("Push Notifications", style: TextStyle(color: Colors.black)),
                    value: isNotificationsEnabled,
                    activeColor: const Color(0xFF0A417A),
                    onChanged: (value) {
                      ref.read(settingsProvider.notifier).toggleNotifications(value);
                    },
                  ),
                  const Divider(height: 1, color: Colors.black12),
                  ListTile(
                    leading: const Icon(Icons.language, color: Color(0xFF0A417A)),
                    title: const Text("Language", style: TextStyle(color: Colors.black)),
                    trailing: const Text("English", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    onTap: () {},
                  ),
                ],
              ),

              _buildSectionHeader("Data & Management"),
              _buildSettingsCard(
                children: [
                  ListTile(
                    leading: const Icon(Icons.security, color: Color(0xFF0A417A)),
                    title: const Text("Security & Privacy", style: TextStyle(color: Colors.black)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SecurityPrivacyScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1, color: Colors.black12),
                ],
              ),

              const SizedBox(height: 32),

              /// LOGOUT BUTTON
              Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(authNotifierProvider.notifier).logout();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    foregroundColor: Colors.red,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text("Log Out", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14, 
          fontWeight: FontWeight.bold, 
          color: Colors.grey.shade700 // Dark grey for section headers
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }
}