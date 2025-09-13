import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_first_application/utils/app_colors.dart';
import 'package:my_first_application/utils/app_local_storage.dart';
import 'package:my_first_application/views/booking/upcoming_bookings.dart';
import 'package:my_first_application/widgets/custom_app_bar.dart';
import 'package:my_first_application/widgets/custom_drawer.dart';

import 'booking/doctor_appointment_screen.dart';
import 'booking/doctor_list_screen.dart';
import 'chats/chat_list_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _role = "";
  Map<String, dynamic>? _bookingData; // ✅ bookingData stored here

  @override
  void initState() {
    super.initState();
    _loadUserRole();
    _loadUpcomingBooking();
  }

  Future<void> _loadUserRole() async {
    String role = await LocalStorage.getUserRole();
    if (mounted) {
      setState(() {
        _role = role.toLowerCase();
      });
    }
  }

  Future<void> _loadUpcomingBooking() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    try {
      Query query = FirebaseFirestore.instance.collection('bookings');

      // Filter based on role
      if (_role == "doctor") {
        query = query.where('doctorId', isEqualTo: uid);
      } else {
        query = query.where('patientId', isEqualTo: uid);
      }

      // Only future bookings
      query = query
          .where('date', isGreaterThan: Timestamp.fromDate(DateTime.now()))
          .orderBy('date', descending: false)
          .limit(1);

      QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        final bookingDoc = snapshot.docs.first.data() as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _bookingData = bookingDoc;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _bookingData = null;
          });
        }
      }
    } catch (e) {
      print("Error fetching bookings: $e");
      if (mounted) {
        setState(() {
          _bookingData = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomAppDrawer(),
      appBar: CustomAppBar(
        title: "Home",
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
        appBarColor: AppColors.appGreen,
        appBarTintColor: AppColors.appGreen,
        appBarTextColor: AppColors.white,
      ),
      backgroundColor: AppColors.lightGreen,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome Back 👋",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.appBlack,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _role == "doctor"
                  ? "Manage your appointments and connect with patients."
                  : "Book your next appointment and chat with doctors.",
              style: TextStyle(
                fontSize: 14,
                color: AppColors.appGrey,
              ),
            ),
            const SizedBox(height: 20),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: _buildQuickAction(
                    title: _role == "doctor"
                        ? "View Appointments"
                        : "Find Doctors",
                    icon: _role == "doctor"
                        ? Icons.calendar_today_rounded
                        : Icons.local_hospital_rounded,
                    iconColor: AppColors.appPurple,
                    onTap: () {
                      if (_role == "doctor") {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DoctorAppointmentsScreen(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DoctorsListScreen(),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildQuickAction(
                    title: "View Chats",
                    icon: Icons.chat_bubble_rounded,
                    iconColor: AppColors.appYellow,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChatListScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            Text(
              "Upcoming Bookings",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.appBlack,
              ),
            ),
            const SizedBox(height: 12),

            if (_bookingData != null && _role.isNotEmpty)
              BookingCard(
                key: UniqueKey(), // ✅ prevent duplicate key reuse
                role: _role,
                bookingData: _bookingData!,
              )
            else
              const Text(
                "No upcoming bookings found.",
                style: TextStyle(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.appWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: iconColor),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.appBlack,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
