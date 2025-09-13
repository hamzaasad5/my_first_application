import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/app_colors.dart';

class BookingCard extends StatefulWidget {
  final Map<String, dynamic> bookingData;
  final String role;

  const BookingCard({
    Key? key,
    required this.bookingData,
    required this.role,
  }) : super(key: key);

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  late DateTime bookingDate;
  late Duration timeLeft;
  Timer? countdownTimer;

  @override
  void initState() {
    super.initState();

    if (widget.bookingData['date'] is DateTime) {
      bookingDate = widget.bookingData['date'];
    } else {
      // In case it's Firestore Timestamp
      bookingDate = (widget.bookingData['date']).toDate();
    }

    timeLeft = bookingDate.difference(DateTime.now());
    _startCountdown();
  }

  void _startCountdown() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      final remaining = bookingDate.difference(now);
      if (remaining.isNegative) {
        countdownTimer?.cancel();
      }
      if (mounted) {
        setState(() {
          timeLeft = remaining.isNegative ? Duration.zero : remaining;
        });
      }
    });
  }

  String _formatCountdown(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    if (duration.inDays > 0) {
      return "${duration.inDays}d ${hours % 24}h ${minutes}m";
    } else {
      return "${hours}h ${minutes}m ${seconds}s";
    }
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.role == "doctor"
        ? widget.bookingData['patientName']
        : widget.bookingData['doctorName'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.appWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.lightGreen,
            child: Text(
              displayName.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: AppColors.appGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.appBlack,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat("dd MMM yyyy, hh:mm a").format(bookingDate),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.appGrey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCountdown(timeLeft),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.appGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
