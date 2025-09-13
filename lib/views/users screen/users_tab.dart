import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../chats/chats.dart';
import '../../utils/app_colors.dart';

class UsersTabsScreen extends StatelessWidget {
  const UsersTabsScreen({super.key});

  final List<String> roles = const ["Doctor", "Patient"];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: roles.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.appGreen,
          title: const Text(
            "Find Users",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          bottom: TabBar(
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: roles[0].capitalize()),
              Tab(text: roles[1].capitalize()),
            ],
          ),
        ),
        body: TabBarView(
          children: roles.map((role) => UsersList(role: role)).toList(),
        ),
      ),
    );
  }
}

class UsersList extends StatelessWidget {
  final String role;
  const UsersList({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("users")
          .where("role", isEqualTo: role)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error loading $role"));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text("No $role found"));
        }

        var users = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: users.length,
          itemBuilder: (context, index) {
            var user = users[index].data() as Map<String, dynamic>;

            String userName = user["name"] ?? "Unknown";
            String? profilePic = user["profilePic"];
            String initials = userName.isNotEmpty
                ? userName.trim().split(' ').map((e) => e[0]).take(2).join()
                : "?";

            return Card(
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 22, // 🔹 Smaller avatar so it doesn’t hit the edges
                  backgroundColor: AppColors.appGreen.withOpacity(0.1),
                  backgroundImage: profilePic != null &&
                      profilePic.toString().isNotEmpty
                      ? NetworkImage(profilePic)
                      : null,
                  child: (profilePic == null || profilePic.isEmpty)
                      ? Text(
                    initials,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.appGreen,
                    ),
                  )
                      : null,
                ),
                title: Text(
                  userName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                // 🔹 Email removed for privacy
                trailing: IconButton(
                  icon: Icon(Icons.chat_bubble_outline,
                      color: AppColors.appGreen),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatsScreen(
                          otherUserId: users[index].id,
                          otherUserName: userName,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

extension StringCasing on String {
  String capitalize() =>
      isNotEmpty ? "${this[0].toUpperCase()}${substring(1)}" : this;
}
