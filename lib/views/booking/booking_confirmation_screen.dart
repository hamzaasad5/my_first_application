// lib/views/booking_module/booking_confirmation_screen.dart
import 'package:flutter/material.dart';
import 'my_appointments_screen.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String appointmentId;
  final String doctorName;
  final DateTime dateTime;

  const BookingConfirmationScreen({
    super.key,
    required this.appointmentId,
    required this.doctorName,
    required this.dateTime,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = "${dateTime.day}/${dateTime.month}/${dateTime.year} at ${TimeOfDay(hour: dateTime.hour, minute: dateTime.minute).format(context)}";

    return Scaffold(
      appBar: AppBar(title: const Text("Booking Confirmed")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 72),
            const SizedBox(height: 18),
            Text("Your appointment request is sent!", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text("Doctor: $doctorName", style: const TextStyle(fontSize: 16)),
            Text("When: $formatted", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Go to My Appointments screen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MyAppointmentsScreen()),
                );
              },
              child: const Text("View My Appointments"),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text("Back to Home"),
            ),
          ],
        ),
      ),
    );
  }
}
