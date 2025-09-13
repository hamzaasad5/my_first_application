// lib/views/booking_module/doctor_appointments_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../chats/chats.dart'; // if doctor wants to chat with patient

class DoctorAppointmentsScreen extends StatelessWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Scaffold(body: Center(child: Text("Please login")));

    return Scaffold(
      appBar: AppBar(title: const Text("Patient Appointments")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('doctorId', isEqualTo: user.uid)
            .orderBy('dateTime', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || snap.data!.docs.isEmpty) return const Center(child: Text("No appointments yet"));

          final docs = snap.data!.docs;
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const Divider(),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final docId = docs[i].id;
              final patientName = d['patientName'] ?? 'Patient';
              final patientId = d['patientId'] ?? '';
              final ts = d['dateTime'] as Timestamp?;
              final dateTime = ts?.toDate();
              final status = (d['status'] ?? '').toString().toLowerCase();
              final note = d['note'] ?? "";

              final formattedDateTime = dateTime == null ? 'Unknown' : "${dateTime.day}/${dateTime.month}/${dateTime.year} • ${TimeOfDay(hour: dateTime.hour, minute: dateTime.minute).format(context)}";

              return ListTile(
                leading: CircleAvatar(child: Text(patientName.isNotEmpty ? patientName[0] : 'P')),
                title: Text(patientName),
                subtitle: Text("$formattedDateTime\nStatus: ${status[0].toUpperCase()}${status.substring(1)}${note.isNotEmpty ? '\nNote: $note' : ''}"),
                isThreeLine: true,
                trailing: _actionButtons(context, docId, status),
                onTap: () {
                  // If confirmed, open chat with patient; else show detail dialog
                  if (status == 'confirmed') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatsScreen(otherUserId: patientId, otherUserName: patientName),
                      ),
                    );
                  } else {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(patientName),
                        content: Text("When: $formattedDateTime\nStatus: ${status[0].toUpperCase()}${status.substring(1)}\n\nNote: $note"),
                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))],
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _actionButtons(BuildContext context, String appointmentDocId, String status) {
    if (status == 'pending') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.green),
            onPressed: () {
              FirebaseFirestore.instance.collection('appointments').doc(appointmentDocId).update({'status': 'confirmed'});
            },
            tooltip: "Confirm",
          ),
          IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red),
            onPressed: () {
              FirebaseFirestore.instance.collection('appointments').doc(appointmentDocId).update({'status': 'rejected'});
            },
            tooltip: "Reject",
          ),
        ],
      );
    } else {
      return Chip(
        label: Text(status[0].toUpperCase() + status.substring(1)),
        backgroundColor: status == 'confirmed' ? Colors.green.withOpacity(0.12) : Colors.grey.withOpacity(0.12),
        labelStyle: TextStyle(color: status == 'confirmed' ? Colors.green : Colors.grey[700]),
      );
    }
  }
}
