import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doctor_booking_app/features/admin/providers/admin_provider.dart';

class SearchDoctorDialog extends ConsumerStatefulWidget {
  final List<String> availableSpecialties;
  final String? initialSpecialty;

  const SearchDoctorDialog({
    super.key,
    required this.availableSpecialties,
    this.initialSpecialty,
  });

  @override
  ConsumerState<SearchDoctorDialog> createState() => _SearchDoctorDialogState();
}

class _SearchDoctorDialogState extends ConsumerState<SearchDoctorDialog> {
  String _searchQuery = "";
  late String _selectedSpecialty;

  @override
  void initState() {
    super.initState();
    _selectedSpecialty = widget.initialSpecialty ?? "All";
  }

  @override
  Widget build(BuildContext context) {
    final doctorsAsync = ref.watch(allDoctorsProvider);

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Search Doctors",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              autofocus: true,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: "Enter doctor name...",
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.trim().toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),

            // Specialties Filter
            const Text("Specialty", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.availableSpecialties.map((spec) {
                  final isSelected = _selectedSpecialty == spec;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(spec),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedSpecialty = spec;
                          });
                        }
                      },
                      selectedColor: const Color(0xFF488C8A),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      backgroundColor: Colors.grey.shade100,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Results List
            const Text("Results", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 18)),
            const SizedBox(height: 10),
            Expanded(
              child: doctorsAsync.when(
                data: (doctors) {
                  // Filter by Specialty
                  var filtered = _selectedSpecialty == "All"
                      ? doctors
                      : doctors.where((d) => d.specialty == _selectedSpecialty).toList();

                  // Filter by Name
                  if (_searchQuery.isNotEmpty) {
                    filtered = filtered.where((d) => d.name.toLowerCase().contains(_searchQuery)).toList();
                  }

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text("No doctors found matching your criteria.", style: TextStyle(color: Colors.grey)),
                    );
                  }

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF488C8A).withOpacity(0.1),
                            radius: 30,
                            child: const Icon(Icons.person, color: Color(0xFF488C8A)),
                          ),
                          title: Text(
                            "Dr. ${doc.name}",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16),
                          ),
                          subtitle: Text(doc.specialty ?? "General Physician", style: TextStyle(color: Colors.grey.shade700)),
                          trailing: ElevatedButton(
                            onPressed: () {
                              // Return the selected doctor ID
                              Navigator.pop(context, doc);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF488C8A),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("Select"),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF488C8A))),
                error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.redAccent))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
