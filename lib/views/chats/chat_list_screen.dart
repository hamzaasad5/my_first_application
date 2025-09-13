import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../utils/app_colors.dart';
import 'chats.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';

    DateTime dateTime;
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else if (timestamp is int) {
      dateTime = DateTime.fromMillisecondsSinceEpoch(
        timestamp.toString().length == 10 ? timestamp * 1000 : timestamp,
      );
    } else {
      return '';
    }

    DateTime now = DateTime.now();

    if (DateFormat('yyyy-MM-dd').format(dateTime) ==
        DateFormat('yyyy-MM-dd').format(now)) {
      return DateFormat('hh:mm a').format(dateTime);
    } else if (now.difference(dateTime).inDays == 1) {
      return 'Yesterday';
    } else {
      return DateFormat('EEEE').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: AppColors.lightGreen,
      appBar: AppBar(
        backgroundColor: AppColors.appGreen,
        title: const Text(
          "Chats",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Fetch chats where current user is a participant
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('participants', arrayContains: currentUserId)
            .snapshots(),
        builder: (context, chatSnapshot) {
          if (!chatSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final chats = chatSnapshot.data!.docs;

          if (chats.isEmpty) {
            return const Center(
              child: Text(
                "No conversations yet",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chatDoc = chats[index];
              final participants = List<String>.from(chatDoc['participants']);
              final otherUserId = participants.firstWhere(
                    (id) => id != currentUserId,
                orElse: () => '',
              );

              if (otherUserId.isEmpty) return const SizedBox();

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(otherUserId)
                    .get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const SizedBox();
                  }

                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>? ?? {};
                  final name = userData['name'] ?? "Unknown";
                  final photoUrl = userData['photoUrl'];

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('chats')
                        .doc(chatDoc.id)
                        .collection('messages')
                        .orderBy('timestamp', descending: true)
                        .limit(1)
                        .snapshots(),
                    builder: (context, msgSnapshot) {
                      dynamic lastMsgTime;
                      String lastMsgText = "";
                      bool isUnread = false;

                      if (msgSnapshot.hasData &&
                          msgSnapshot.data!.docs.isNotEmpty) {
                        var lastMsg = msgSnapshot.data!.docs.first;
                        Map<String, dynamic> msgData =
                        lastMsg.data() as Map<String, dynamic>;

                        if (!msgData.containsKey('isRead')) {
                          lastMsg.reference.update({'isRead': false});
                          msgData['isRead'] = false;
                        }

                        isUnread = !(msgData['isRead'] ?? true) &&
                            msgData['senderId'] != currentUserId;
                        lastMsgTime = msgData['timestamp'];
                        lastMsgText = msgData['text'] ?? "";
                      }

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatsScreen(
                                otherUserId: otherUserId,
                                otherUserName: name,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.appWhite,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.lightGreen,
                                backgroundImage: (photoUrl != null && photoUrl.toString().isNotEmpty)
                                    ? NetworkImage(photoUrl)
                                    : null,
                                child: (photoUrl == null || photoUrl.toString().isEmpty)
                                    ? Text(
                                  name.isNotEmpty
                                      ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
                                      : "?",
                                  style: TextStyle(
                                    color: AppColors.appGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                    : null,
                              ),

                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            name,
                                            style: TextStyle(
                                              fontWeight: isUnread
                                                  ? FontWeight.bold
                                                  : FontWeight.w600,
                                              fontSize: 16,
                                              color: AppColors.appBlack,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          _formatTimestamp(lastMsgTime),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.appGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      lastMsgText.isNotEmpty
                                          ? lastMsgText
                                          : "No messages yet",
                                      style: TextStyle(
                                        color: AppColors.appGrey,
                                        fontStyle: lastMsgText.isEmpty
                                            ? FontStyle.italic
                                            : FontStyle.normal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
