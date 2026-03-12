import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';
import 'package:doctor_booking_app/shared/widgets/recent_activity_card.dart';
import 'package:doctor_booking_app/shared/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../screens/manage_doctors_screen.dart';
import '../../screens/all_appointments_screen.dart';
import '../../screens/all_patients_screen.dart';
import '../../screens/settings_screen.dart';
import '../../screens/add_doctor_screen.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const _DashboardHomeView(),
    const ManageDoctorsScreen(),
    const AllAppointmentsScreen(),
    const AllPatientsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Updated to your new requested color #0A417A
        color: const Color(0xFF0A417A), 
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: _buildStandardNavbar(),
    );
  }

  // Standard sticky solid navbar
  Widget _buildStandardNavbar() {
    return BottomNavigationBar(
      backgroundColor: Colors.white,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      currentIndex: _selectedIndex,
      onTap: (i) => setState(() => _selectedIndex = i),
      selectedItemColor: const Color(0xFF0A417A), // Updated to match background
      unselectedItemColor: Colors.grey.shade400,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: "Doctors"),
        BottomNavigationBarItem(icon: Icon(Icons.event_note_rounded), label: "Appointments"),
        BottomNavigationBarItem(icon: Icon(Icons.group_rounded), label: "Patients"),
        BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: "Settings"),
      ],
    );
  }
}

class _DashboardHomeView extends ConsumerWidget {
  const _DashboardHomeView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctorsAsync = ref.watch(allDoctorsProvider);
    final patientsAsync = ref.watch(allPatientsProvider);
    final appointmentsAsync = ref.watch(allAppointmentsProvider);
    final activitiesAsync = ref.watch(recentActivitiesProvider);

    final docCount = doctorsAsync.maybeWhen(data: (d) => d.length.toString(), orElse: () => "0");
    final patCount = patientsAsync.maybeWhen(data: (p) => p.length.toString(), orElse: () => "0");
    final apptCount = appointmentsAsync.maybeWhen(data: (a) => a.length.toString(), orElse: () => "0");

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          automaticallyImplyLeading: false,
          expandedHeight: 120.0,
          floating: true,
          pinned: true,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.1),
          backgroundColor: Colors.white, 
          flexibleSpace: const FlexibleSpaceBar(
            title: Text(
              "Admin Dashboard",
              style: TextStyle(
                color: Color(0xFF0A417A), // Admin Blue
                fontWeight: FontWeight.bold, 
                fontSize: 18
              ),
            ),
            titlePadding: EdgeInsets.only(left: 16, bottom: 16),
            centerTitle: false,
          ),
          actions: [
             IconButton(
               icon: const Icon(Icons.person_add_alt_1, color: Color(0xFF0A417A)), // Admin Blue
               onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddDoctorScreen())),
             ),
             const SizedBox(width: 8),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16.0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text("Quick Stats", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: StatCard(title: "Doctors", value: docCount, icon: Icons.people)),
                    const SizedBox(width: 7),
                    Expanded(child: StatCard(title: "Patients", value: patCount, icon: Icons.check_circle)),
                    const SizedBox(width: 7),
                    Expanded(child: StatCard(title: "Appts", value: apptCount, icon: Icons.hourglass_bottom)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text("Recent Activities", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                activitiesAsync.when(
                  data: (activities) => RecentActivityCard(activities: activities),
                  loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
                  error: (err, stack) => Text("Error: $err", style: const TextStyle(color: Colors.redAccent)),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }
}