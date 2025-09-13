// lib/views/booking_module/book_appointment_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'booking_confirmation_screen.dart';

class BookAppointmentScreen extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final String specialization;

  const BookAppointmentScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialization,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final TextEditingController noteController = TextEditingController();
  bool isBooking = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => selectedTime = picked);
  }

  DateTime? _combinedDateTime() {
    if (selectedDate == null || selectedTime == null) return null;
    return DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );
  }

  Future<void> _confirmBooking() async {
    final dt = _combinedDateTime();
    if (dt == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select date and time")));
      return;
    }

    setState(() => isBooking = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final patientDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final patientName = (patientDoc.exists && patientDoc.data()!=null) ? (patientDoc['name'] ?? user.email ?? "Patient") : (user.email ?? "Patient");

      final appointmentRef = await FirebaseFirestore.instance.collection('appointments').add({
        'doctorId': widget.doctorId,
        'doctorName': widget.doctorName,
        'specialization': widget.specialization,
        'patientId': user.uid,
        'patientName': patientName,
        'dateTime': Timestamp.fromDate(dt),
        'status': 'pending',
        'note': noteController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookingConfirmationScreen(
              appointmentId: appointmentRef.id,
              doctorName: widget.doctorName,
              dateTime: dt,
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
    } finally {
      if (mounted) setState(() => isBooking = false);
    }
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = "Book with Dr. ${widget.doctorName}";

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("${widget.doctorName} • ${widget.specialization}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(selectedDate == null ? "Select date" : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"),
              onTap: _pickDate,
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text(selectedTime == null ? "Select time" : selectedTime!.format(context)),
              onTap: _pickTime,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Note (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            isBooking
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _confirmBooking,
                icon: const Icon(Icons.check),
                label: const Text("Confirm Booking"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
