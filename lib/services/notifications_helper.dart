// lib/services/notifications_helper.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

/// Call NotificationsHelper.init(context) once (e.g. in main or after login)
/// This will:
///  - ask permission (iOS)
///  - get FCM token and store it in users collection
///  - listen for foreground messages and navigate on tap payload
class NotificationsHelper {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Initialize FCM: must be called after Firebase.initializeApp()
  static Future<void> init(BuildContext context) async {
    // Request permission (iOS)
    if (Platform.isIOS) {
      await _fcm.requestPermission(alert: true, badge: true, sound: true);
    }

    // Get token and save to Firestore under users collection (document = uid)
    final token = await _fcm.getToken();
    if (token != null) {
      await _saveTokenToUserDoc(token);
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      // Optionally show an in-app dialog/snackbar for foreground notifications
      final title = msg.notification?.title ?? '';
      final body = msg.notification?.body ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$title\n$body"), duration: const Duration(seconds: 3)),
      );
    });

    // When app is opened from a terminated state by tapping a notification
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleMessageTap(context, message.data);
      }
    });

    // When the app is in background and user taps the notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageTap(context, message.data);
    });
  }

  static Future<void> _saveTokenToUserDoc(String token) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fcmToken': token,
      }, SetOptions(merge: true));
    } catch (e) {
      // ignore errors for now
      debugPrint('Error saving FCM token: $e');
    }
  }

  /// Handle the notification payload (data) and navigate to appropriate screen
  /// Example payload fields:
  ///  { "screen": "appointment_details", "dataId": "someAppointmentId" }
  static void _handleMessageTap(BuildContext context, Map<String, dynamic> data) {
    final screen = data['screen'] as String? ?? '';
    final dataId = data['dataId'] as String? ?? '';

    if (screen == 'appointment_details') {
      Navigator.pushNamed(context, '/appointmentDetails', arguments: {'appointmentId': dataId});
    } else if (screen == 'chat') {
      Navigator.pushNamed(context, '/chat', arguments: {'otherUserId': data['otherUserId'], 'otherUserName': data['otherUserName']});
    } else if (screen == 'appointments_list') {
      Navigator.pushNamed(context, '/patientAppointments');
    } else {
      // default: go to notifications screen
      Navigator.pushNamed(context, '/notifications');
    }
  }
}
