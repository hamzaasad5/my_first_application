// lib/views/booking_module/doctors_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'booking_screen_for_patients.dart';

class DoctorsListScreen extends StatelessWidget {
  const DoctorsListScreen({super.key});

  Future<String> _currentUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return '';
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    return (doc.exists && doc.data() != null) ? (doc['role'] ?? '') : '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Available Doctors")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'Doctor')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No doctors available"));
          }

          final docs = snapshot.data!.docs;
          return FutureBuilder<String>(
            future: _currentUserRole(),
            builder: (context, roleSnap) {
              if (roleSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final currentRole = (roleSnap.data ?? '').toLowerCase();

              return ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, idx) {
                  final d = docs[idx].data() as Map<String, dynamic>;
                  final docId = docs[idx].id;
                  final name = d['name'] ?? 'Unnamed Doctor';
                  final specialization = d['specialization'] ?? 'General';

                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(name),
                    subtitle: Text(specialization),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      // Prevent doctors from booking themselves
                      if (currentRole == 'doctor' && FirebaseAuth.instance.currentUser?.uid == docId) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("You cannot book an appointment with yourself.")),
                        );
                        return;
                      }
                      if (currentRole == 'doctor') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Doctors cannot create bookings here.")),
                        );
                        return;
                      }

                      // Patient flow -> open BookAppointmentScreen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookAppointmentScreen(
                            doctorId: docId,
                            doctorName: name,
                            specialization: specialization,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
