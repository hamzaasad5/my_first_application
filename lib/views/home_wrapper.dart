// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// import '../dashboard/bottom_app_bar.dart';
// import 'booking.dart';
// import 'chats/chats.dart';
// import 'home_screen.dart';
//
// class HomeWrapper extends StatefulWidget {
//   const HomeWrapper({super.key});
//
//   @override
//   State<HomeWrapper> createState() => _HomeWrapperState();
// }
//
// class _HomeWrapperState extends State<HomeWrapper> {
//   int _selectedIndex = 0;
//
//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: IndexedStack(
//         index: _selectedIndex, // Switch between screens based on selected index
//         children: const [
//           HomeScreen(),  // Home Screen
//           BookingScreen(),  // Booking Screen (if applicable)
//           ChatsScreen(),  // Chat Screen (if applicable)
//           // Add more screens as needed
//         ],
//       ),
//       bottomNavigationBar: BottomNavBar(
//
//       ),
//     );
//   }
// }