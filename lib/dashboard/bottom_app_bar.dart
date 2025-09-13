// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// import '../views/booking.dart';
// import '../views/chats/chats.dart';
// import '../views/home_screen.dart';
// import '../views/profile_screen/profile_screen.dart';
//
// class BottomNavBar extends StatefulWidget {
//   const BottomNavBar({super.key});
//
//   @override
//   _BottomNavBarState createState() => _BottomNavBarState();
// }
//
// class _BottomNavBarState extends State<BottomNavBar> {
//   int _selectedIndex = 0;
//
//   // Define the screens for each destination
//   // final List<Widget> _screens = [
//   //   HomeScreen(),  // Replace with your actual HomeScreen widget
//   //   BookingScreen(),  // Replace with your actual Booking screen widget
//   //   ChatsScreen(),  // Replace with your actual Chat screen widget
//   //   ProfileScreen(),  // Replace with your actual Profile screen widget
//   // ];
//
//   // Handle tab selection
//   void _onDestinationSelected(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _screens[_selectedIndex],  // Display the selected screen
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: _selectedIndex,
//         onDestinationSelected: _onDestinationSelected,
//         destinations: const [
//           NavigationDestination(icon: Icon(Icons.home), label: "Home"),
//           NavigationDestination(icon: Icon(Icons.badge), label: "Booking"),
//           NavigationDestination(icon: Icon(Icons.chat), label: "Chats"),
//           NavigationDestination(icon: Icon(Icons.account_circle), label: "Profile"),
//         ],
//       ),
//     );
//   }
// }
