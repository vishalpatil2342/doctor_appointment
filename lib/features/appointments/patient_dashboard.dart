import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';
import 'package:doctor_booking_app/features/appointments/providers/appointment_provider.dart';
import 'package:doctor_booking_app/features/auth/domain/entities/app_user.dart';
import 'package:doctor_booking_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:doctor_booking_app/features/auth/presentation/screens/login_screen.dart';
import 'package:doctor_booking_app/shared/widgets/appointment_card.dart';
import 'package:doctor_booking_app/shared/widgets/search_doctor_dialog.dart';
import 'package:doctor_booking_app/screens/patient_edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PatientDashboard extends ConsumerStatefulWidget {
  final String patientName;
  const PatientDashboard({super.key, required this.patientName});

  @override
  ConsumerState<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends ConsumerState<PatientDashboard> {
  int _currentIndex = 0;
  
  // State for Booking
  String? selectedDoctorId;
  DateTime selectedDate = DateTime.now();
  String selectedTime = "";
  String selectedCategory = "All";

  final List<String> categories = ["All", "Cardiologist", "Dermatologist", "Pediatrician", "Neurologist", "General Physician"];

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authStateProvider).value;
    final patientName = currentUser?.name ?? widget.patientName;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _buildBodyContent(ref, patientName, currentUser),
      ),
      bottomNavigationBar: _buildStandardNavbar(),
    );
  }

  Widget _buildBodyContent(WidgetRef ref, String name, AppUser? user) {
    switch (_currentIndex) {
      case 0: return _buildHomeTab(name, user);
      case 1: return _buildAppointmentsTab(user); 
      case 2: return _buildProfileTab(ref, user);
      default: return _buildHomeTab(name, user);
    }
  }

  Widget _buildHomeTab(String name, AppUser? user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(name),
          const SizedBox(height: 20),
          _buildSearchBar(),
          const SizedBox(height: 30),
          _buildSectionTitle("Specialties"),
          _buildSpecialtyList(),
          const SizedBox(height: 30),
          _buildSectionTitle("Upcoming Appointment"),
          _buildUpcomingCard(),
          const SizedBox(height: 30),
          _buildSectionTitle("Book New Session"),
          _buildDoctorSelectionList(),
          const SizedBox(height: 15),
          _buildBookingSelectors(),
          const SizedBox(height: 40),
          _buildConfirmButton(user),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

 Widget _buildAppointmentsTab(AppUser? user) {
    final appointmentsAsync = ref.watch(patientAppointmentsProvider);
    
    // Wrap the entire tab in a Container to apply the background color
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF488C8A), // Teal background
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "My Appointments", 
            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold) // White text
          ),
          const SizedBox(height: 16),
          Expanded(
            child: appointmentsAsync.when(
              data: (appointments) {
                if (appointments.isEmpty) {
                  return const Center(
                    child: Text(
                      "You have no upcoming appointments.", 
                      style: TextStyle(color: Colors.white70) // Off-white text
                    )
                  );
                }
                return ListView.builder(
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final detail = appointments[index];
                    final apptMap = {
                      "patientName": user?.name ?? "Me",
                      "doctorName": "Dr. ${detail.doctor.name}",
                      "date": "${detail.appointment.date.day}/${detail.appointment.date.month}/${detail.appointment.date.year}",
                      "time": "${detail.appointment.date.hour}:${detail.appointment.date.minute.toString().padLeft(2, '0')}",
                      "status": detail.appointment.status,
                    };
                    Color statusColor = detail.appointment.status == "Completed" ? Colors.green : (detail.appointment.status == "Cancelled" ? Colors.red : Colors.blue);
                    
                    // The AppointmentCard already has a white background in its own widget, 
                    // so it will stand out perfectly against the teal here.
                    return AppointmentCard(appointment: apptMap, statusColor: statusColor);
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white) // White loader
              ),
              error: (err, stack) => Center(
                child: Text("Error: $err", style: const TextStyle(color: Colors.redAccent))
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab(WidgetRef ref, AppUser? user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Screen Title (Kept black because the main scaffold background is white)
          const Text(
            "My Profile", 
            style: TextStyle(color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 30),
          
          // Profile Card Container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF488C8A), // New Teal Background
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF488C8A).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50, 
                  backgroundColor: Colors.white.withOpacity(0.2), // Translucent white
                  child: const Icon(Icons.person, size: 50, color: Colors.white) // White icon
                ),
                const SizedBox(height: 16),
                Text(
                  user?.name ?? 'Patient Name', 
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold) // White text
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? "Patient Email", 
                  style: const TextStyle(color: Colors.white70, fontSize: 16) // Off-white text for subtitle
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Edit Profile Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PatientEditProfileScreen()),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF488C8A),
                side: const BorderSide(color: Color(0xFF488C8A), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.edit),
              label: const Text(
                "Edit Profile",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 30),
          _buildLogoutButton(ref),
        ],
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hello,", style: TextStyle(color: Colors.grey.shade600, fontSize: 18)),
              Text(name, style: const TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.bold)),
            ],
          ),
          _buildIconButton(Icons.notifications_none),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () async {
        final selectedDoc = await showDialog<AppUser>(
          context: context,
          builder: (context) => SearchDoctorDialog(
            availableSpecialties: categories,
            initialSpecialty: selectedCategory,
          ),
        );

        if (selectedDoc != null) {
          setState(() {
            selectedCategory = selectedDoc.specialty ?? "All";
            selectedDoctorId = selectedDoc.uid;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Selected Dr. ${selectedDoc.name}")),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100, 
          borderRadius: BorderRadius.circular(20), 
          border: Border.all(color: Colors.grey.shade300)
        ),
        child: const TextField(
          enabled: false,
          style: TextStyle(color: Colors.black),
          decoration: InputDecoration(
            hintText: "Search for doctors...", 
            hintStyle: TextStyle(color: Colors.grey), 
            prefixIcon: Icon(Icons.search, color: Colors.grey), 
            border: InputBorder.none, 
            contentPadding: EdgeInsets.symmetric(vertical: 15)
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12), 
      child: Text(title, style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold))
    );
  }

  Widget _buildSpecialtyList() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = selectedCategory == categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () {
                setState(() { 
                  selectedCategory = categories[index]; 
                  selectedDoctorId = null; 
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF488C8A) : Colors.white, // Updated Color
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF488C8A) : Colors.grey.shade300, // Updated Color
                  ),
                ),
                child: Text(
                  categories[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDoctorSelectionList() {
    final doctorsAsync = ref.watch(allDoctorsProvider);
    return doctorsAsync.when(
      data: (doctors) {
        final filteredDoctors = selectedCategory == "All" ? doctors : doctors.where((d) => d.specialty == selectedCategory).toList();
        if (filteredDoctors.isEmpty) {
          return const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text("No doctors available for this specialty.", style: TextStyle(color: Colors.grey)));
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(16), 
            border: Border.all(color: Colors.grey.shade300)
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedDoctorId,
              hint: const Text("Select a Doctor", style: TextStyle(color: Colors.grey)),
              isExpanded: true,
              dropdownColor: Colors.white,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
              style: const TextStyle(color: Colors.black, fontSize: 16),
              items: filteredDoctors.map((doc) => DropdownMenuItem(value: doc.uid, child: Text("Dr. ${doc.name} - ${doc.specialty}"))).toList(),
              onChanged: (val) => setState(() => selectedDoctorId = val),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(color: Color(0xFF488C8A)), // Updated Color
      error: (e, stack) => Text("Error: $e"),
    );
  }

  Widget _buildBookingSelectors() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                  context: context, 
                  initialDate: selectedDate, 
                  firstDate: DateTime.now(), 
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: Color(0xFF488C8A), // Updated Color
                          onPrimary: Colors.white, 
                          onSurface: Colors.black, 
                        ),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF488C8A), // Updated Color
                          ),
                        ),
                      ),
                      child: child!,
                    );
                  },
              );
              if (picked != null) {
                setState(() {
                  selectedDate = DateTime(
                    picked.year, 
                    picked.month, 
                    picked.day,
                    selectedDate.hour,
                    selectedDate.minute,
                  );
                });
              }
            },
            child: _buildSelector(Icons.calendar_month, "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final pickedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF488C8A), // Updated Color
                        onPrimary: Colors.white, 
                        onSurface: Colors.black, 
                      ),
                      textButtonTheme: TextButtonThemeData(
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF488C8A), // Updated Color
                        ),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              
              if (pickedTime != null && context.mounted) {
                setState(() {
                  selectedTime = pickedTime.format(context);
                  selectedDate = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day,
                    pickedTime.hour,
                    pickedTime.minute,
                  );
                });
              }
            },
            child: _buildSelector(Icons.access_time, selectedTime.isEmpty ? "Select Time" : selectedTime),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(AppUser? user) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF488C8A), // Updated Color
          foregroundColor: Colors.white, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
        ),
        onPressed: () async {
          if (selectedDoctorId == null || selectedTime.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a doctor and a time slot.")));
            return;
          }
          if (user == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error: User session not found.")));
            return;
          }
          try {
            await ref.read(appointmentRepositoryProvider).bookAppointment(patientId: user.uid, doctorId: selectedDoctorId!, date: selectedDate);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Appointment Booked Successfully!")));
              setState(() { 
                selectedDoctorId = null; 
                selectedTime = ""; 
                selectedDate = DateTime.now();
              });
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
          }
        },
        child: const Text("Confirm Appointment", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildLogoutButton(WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          await ref.read(authNotifierProvider.notifier).logout();
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent.withOpacity(0.1), 
          foregroundColor: Colors.redAccent, 
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16), 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
        ),
        icon: const Icon(Icons.logout),
        label: const Text("Logout Account", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStandardContainer({required Widget child}) {
    return Container(
      width: double.infinity, 
      padding: const EdgeInsets.all(24), 
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(24), 
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ]
      ), 
      child: child
    );
  }

  Widget _buildSelector(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16), 
        border: Border.all(color: Colors.grey.shade300)
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF488C8A)), // Updated Color
          const SizedBox(width: 10), 
          Flexible(child: Text(label, style: const TextStyle(color: Colors.black), overflow: TextOverflow.ellipsis))
        ]
      ),
    );
  }

  Widget _buildIconButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12), 
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(15), 
        border: Border.all(color: Colors.grey.shade300)
      ), 
      child: Icon(icon, color: Colors.black)
    );
  }

  Widget _buildUpcomingCard() {
    final appointmentsAsync = ref.watch(patientAppointmentsProvider);
    return appointmentsAsync.when(
      data: (appointments) {
        final upcoming = appointments.where((a) => a.appointment.status == 'Upcoming').toList();
        upcoming.sort((a, b) => a.appointment.date.compareTo(b.appointment.date));
        
        if (upcoming.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF488C8A), // Updated Color
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Text("No upcoming sessions.", style: TextStyle(color: Colors.white70))
            )
          );
        }
        
        final nextAppt = upcoming.first;
        final timeStr = "${nextAppt.appointment.date.hour}:${nextAppt.appointment.date.minute.toString().padLeft(2, '0')}";
        final dateStr = "${nextAppt.appointment.date.day}/${nextAppt.appointment.date.month}/${nextAppt.appointment.date.year}";
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF488C8A), // Updated Color
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF488C8A).withOpacity(0.3), // Updated Color
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ]
          ),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.2), 
              child: const Icon(Icons.calendar_today, color: Colors.white)
            ),
            title: Text(
              "Dr. ${nextAppt.doctor.name}", 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
            ),
            subtitle: Text(
              "$dateStr, $timeStr", 
              style: const TextStyle(color: Colors.white70)
            ),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF488C8A))), // Updated Color
      error: (e, s) => const Center(child: Text("Error loading appointment", style: TextStyle(color: Colors.redAccent))),
    );
  }

  Widget _buildStandardNavbar() {
    return BottomNavigationBar(
      backgroundColor: Colors.white,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      currentIndex: _currentIndex,
      onTap: (i) => setState(() => _currentIndex = i),
      selectedItemColor: const Color(0xFF488C8A), // Updated Color
      unselectedItemColor: Colors.grey.shade400,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), activeIcon: Icon(Icons.calendar_today), label: "Visits"),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}