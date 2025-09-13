import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../views/chats/chats.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_app_button.dart';

class MyAppointmentsScreen extends StatelessWidget {
  const MyAppointmentsScreen({super.key});

  Future<String?> _getUserRole(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data()?['role'];
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        body: Center(
          child: Text(
            "Please login",
            style: TextStyle(color: AppColors.appGrey, fontSize: 16),
          ),
        ),
      );
    }

    return FutureBuilder<String?>(
      future: _getUserRole(user.uid),
      builder: (context, roleSnap) {
        if (!roleSnap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final role = (roleSnap.data ?? 'patient').toLowerCase();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.appGreen,
            title: const Text(
              "My Appointments",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            centerTitle: true,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('appointments')
                .where(role == 'patient' ? 'patientId' : 'doctorId', isEqualTo: user.uid)
                .orderBy('dateTime', descending: true)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snap.hasData || snap.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    role == 'patient'
                        ? "No appointments booked"
                        : "No appointment requests yet",
                    style: TextStyle(color: AppColors.appGrey, fontSize: 16),
                  ),
                );
              }

              final docs = snap.data!.docs;
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  final docId = docs[i].id;

                  final doctorName = data['doctorName'] ?? 'Doctor';
                  final patientName = data['patientName'] ?? 'Patient';
                  final doctorId = data['doctorId'] ?? '';
                  final patientId = data['patientId'] ?? '';

                  final ts = data['dateTime'] as Timestamp?;
                  final dateTime = ts?.toDate();
                  final status = (data['status'] ?? 'pending').toLowerCase();
                  final note = data['note'] ?? '';

                  final formattedDateTime = dateTime == null
                      ? 'Unknown'
                      : "${dateTime.day}/${dateTime.month}/${dateTime.year} • "
                      "${TimeOfDay(hour: dateTime.hour, minute: dateTime.minute).format(context)}";

                  Color statusColor;
                  switch (status) {
                    case 'confirmed':
                      statusColor = AppColors.appGreen;
                      break;
                    case 'rejected':
                      statusColor = AppColors.appRed;
                      break;
                    default:
                      statusColor = AppColors.appYellow;
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.appGreen.withOpacity(0.15), // light green background
                                child: Text(
                                  role == 'patient'
                                      ? (doctorName.isNotEmpty ? doctorName[0] : 'D')
                                      : (patientName.isNotEmpty ? patientName[0] : 'P'),
                                  style: TextStyle(
                                    color: AppColors.appGreen, // green initials
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  role == 'patient' ? doctorName : patientName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  status[0].toUpperCase() + status.substring(1),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formattedDateTime,
                            style: TextStyle(color: AppColors.appGrey),
                          ),
                          if (note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              "Note: $note",
                              style: TextStyle(color: AppColors.appGrey, fontSize: 13),
                            ),
                          ],
                          const SizedBox(height: 12),
                          if (role == 'patient')
                            _buildPatientActions(context, status, doctorId, doctorName)
                          else
                            _buildDoctorActions(docId),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPatientActions(BuildContext context, String status, String doctorId, String doctorName) {
    if (status == 'confirmed') {
      return SizedBox(
        width: double.infinity,
        child: CustomAppButton(
          text: "Chat",
          backgroundColor: AppColors.appGreen,
          textColor: Colors.white,
          borderRadius: 8.0,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatsScreen(
                  otherUserId: doctorId,
                  otherUserName: doctorName,
                ),
              ),
            );
          },
        )

      );
    } else if (status == 'rejected') {
      return Text(
        "The doctor rejected your appointment. Please choose another date.",
        style: TextStyle(color: AppColors.appRed, fontSize: 13),
      );
    } else {
      return Text(
        "Pending approval",
        style: TextStyle(color: AppColors.appYellow, fontSize: 13),
      );
    }
  }

  Widget _buildDoctorActions(String docId) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.appGreen),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('appointments')
                  .doc(docId)
                  .update({'status': 'confirmed'});
            },
            icon: const Icon(Icons.check, size: 18),
            label: const Text("Accept"),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.appRed),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('appointments')
                  .doc(docId)
                  .update({'status': 'rejected'});
            },
            icon: const Icon(Icons.close, size: 18),
            label: const Text("Reject"),
          ),
        ),
      ],
    );
  }
}
