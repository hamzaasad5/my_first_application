// lib/views/notifications/notifications_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text("Please login")));
    }

    final q = FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder<QuerySnapshot>(
        stream: q.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(child: Text('No notifications'));
          }

          final docs = snap.data!.docs;
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, idx) {
              final d = docs[idx];
              final data = d.data() as Map<String, dynamic>;
              final title = data['title'] ?? '';
              final body = data['body'] ?? '';
              final screen = data['screen'] ?? '';
              final dataId = data['dataId'] ?? '';
              final read = data['read'] ?? false;
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

              return ListTile(
                leading: Icon(read ? Icons.notifications_none : Icons.notifications_active, color: read ? Colors.grey : Colors.blue),
                title: Text(title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(body),
                    if (createdAt != null) Text("${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute}", style: const TextStyle(fontSize: 11)),
                  ],
                ),
                tileColor: read ? null : Colors.blue.withOpacity(0.03),
                onTap: () async {
                  // mark as read
                  await d.reference.update({'read': true});
                  // navigate according to screen field
                  if (screen == 'appointment_details') {
                    Navigator.pushNamed(context, '/appointmentDetails', arguments: {'appointmentId': dataId});
                  } else if (screen == 'chat') {
                    Navigator.pushNamed(context, '/chat', arguments: {'otherUserId': data['otherUserId'], 'otherUserName': data['otherUserName']});
                  } else if (screen == 'appointments_list') {
                    Navigator.pushNamed(context, '/patientAppointments');
                  } else {
                    // default fallback
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No action defined for this notification')));
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
