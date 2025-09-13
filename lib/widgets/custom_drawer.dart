import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_first_application/views/chats/chat_list_screen.dart';
import 'package:my_first_application/views/home_screen.dart';
import 'package:my_first_application/views/booking/doctor_appointment_screen.dart';
import 'package:my_first_application/views/booking/patient_appointments_screen.dart';
import 'package:my_first_application/views/notifcations_screen.dart';
import 'package:my_first_application/views/profile_screen/profile_screen.dart';
import 'package:my_first_application/views/users screen/users_tab.dart';
import 'package:my_first_application/widgets/custom_app_bar.dart';
import '../utils/app_colors.dart';
import '../utils/app_local_storage.dart';
import '../views/auth/login.dart';
import '../views/booking/my_appointments_screen.dart';

class CustomAppDrawer extends StatefulWidget {
  const CustomAppDrawer({super.key});

  @override
  State<CustomAppDrawer> createState() => _CustomAppDrawerState();
}

class _CustomAppDrawerState extends State<CustomAppDrawer> {
  String _userName = "Loading...";
  String _userProfilePic = "";
  String _role = "";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    User? firebaseUser = FirebaseAuth.instance.currentUser;

    String name = firebaseUser?.displayName ?? await LocalStorage.getUserName();
    String profilePic =
        firebaseUser?.photoURL ?? await LocalStorage.getUserProfilePic();
    String role = await LocalStorage.getUserRole();

    setState(() {
      _userName = name.isNotEmpty ? name : "User";
      _userProfilePic = profilePic;
      _role = role.toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Drawer(
        elevation: 4,
        width: 250,
        child: Column(
          children: [
            Container(
              color: AppColors.appGreen,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 50),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26, // smaller to avoid touching edges
                    backgroundColor: Colors.white.withOpacity(0.2),
                    backgroundImage: _userProfilePic.isNotEmpty
                        ? NetworkImage(_userProfilePic)
                        : null,
                    child: _userProfilePic.isEmpty
                        ? Text(
                      _userName.isNotEmpty ? _userName[0] : "?",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    Text(
                      _userName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _role.isNotEmpty
                          ? _role[0].toUpperCase() + _role.substring(1)
                          : "Unknown Role",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],)

                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _drawerCard(
                    icon: Icons.home,
                    title: "Home",
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerCard(
                    icon: Icons.event_note,
                    title: "My Appointments",
                    onTap: () {
                      if (_role == "doctor") {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const DoctorAppointmentsScreen(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const MyAppointmentsScreen(),
                          ),
                        );
                      }
                    },
                  ),
                  _drawerCard(
                    icon: Icons.notifications_none,
                    title: "Notifications",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerCard(
                    icon: Icons.group_outlined,
                    title: "Find Users",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UsersTabsScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerCard(
                    icon: Icons.chat_bubble_outline,
                    title: "Chats",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChatListScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerCard(
                    icon: Icons.person_outline,
                    title: "Profile",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: _drawerCard(
                icon: Icons.logout,
                title: "Logout",
                color: Colors.redAccent,
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  await LocalStorage.clearUserData();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                        (route) => false,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.appGreen),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        onTap: onTap,
      ),
    );
  }
}
