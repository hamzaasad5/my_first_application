import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../utils/app_local_storage.dart';
import '../chats/chats.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  State<PatientAppointmentsScreen> createState() => _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState extends State<PatientAppointmentsScreen> {
  String? patientId;

  @override
  void initState() {
    super.initState();
    _loadPatientId();
  }

  Future<void> _loadPatientId() async {
    // Assuming patientId is stored in SharedPreferences as username or uid
    final id = await LocalStorage.getUserName();
    setState(() {
      patientId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (patientId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("My Appointments")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('patientId', isEqualTo: patientId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final appointments = snapshot.data!.docs;

          if (appointments.isEmpty) {
            return const Center(child: Text("No appointments found"));
          }

          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              final status = appointment['status'];
              final doctorName = appointment['doctorName'];
              final date = (appointment['appointmentDate'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.medical_services, color: Colors.blue),
                  title: Text(doctorName),
                  subtitle: Text(
                    "${date.day}/${date.month}/${date.year} - ${status.toUpperCase()}",
                    style: TextStyle(
                      color: status == 'Confirmed'
                          ? Colors.green
                          : (status == 'Rejected' ? Colors.red : Colors.orange),
                    ),
                  ),
                  trailing: status == 'Confirmed'
                      ? IconButton(
                    icon: const Icon(Icons.chat, color: Colors.blue),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatsScreen(
                            otherUserId: appointment['doctorId'],
                            otherUserName: doctorName,
                          ),
                        ),
                      );
                    },
                  )
                      : const SizedBox.shrink(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
