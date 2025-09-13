import 'package:flutter/material.dart';
import 'package:my_first_application/views/chats/chat_list_screen.dart';
import 'package:my_first_application/views/chats/chats.dart';
import 'package:my_first_application/views/home_screen.dart';
import 'package:my_first_application/views/profile_screen/profile_screen.dart';
import 'package:my_first_application/views/auth/login.dart';
import 'package:my_first_application/utils/app_local_storage.dart';

import '../views/booking/doctor_appointment_screen.dart';
import '../views/booking/doctor_list_screen.dart';
import '../views/booking/my_appointments_screen.dart';
import '../views/booking/patient_appointments_screen.dart'; // ✅ Added import
import '../views/notifcations_screen.dart';
import 'app_routes.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.homeScreen:
        return MaterialPageRoute(builder: (context) => const HomeScreen());

      case AppRoutes.chatListScreen:
        return MaterialPageRoute(builder: (context) => const ChatListScreen());

      case AppRoutes.chatScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => ChatsScreen(
            otherUserId: args?['otherUserId'] ?? '',
            otherUserName: args?['otherUserName'] ?? 'Chat',
          ),
        );

      case AppRoutes.bookingScreen:
        return MaterialPageRoute(
          builder: (context) {
            final role = LocalStorage.getUserRoleSync();
            if (role.toLowerCase() == "doctor") {
              return const DoctorAppointmentsScreen();
            } else {
              return const DoctorsListScreen();
            }
          },
        );

      case AppRoutes.appointmentsScreen: // ✅ New case
        return MaterialPageRoute(
          builder: (context) => const MyAppointmentsScreen(),
        );

      case AppRoutes.notificationsScreen:
        return MaterialPageRoute(
            builder: (context) => const NotificationsScreen());

      case AppRoutes.profileScreen:
        return MaterialPageRoute(builder: (context) => const ProfileScreen());

      case AppRoutes.loginScreen:
        return MaterialPageRoute(builder: (context) => const LoginScreen());

      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text("Something went wrong")),
          ),
        );
    }
  }
}
