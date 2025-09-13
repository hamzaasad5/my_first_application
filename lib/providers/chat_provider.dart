import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/firebase_chat_services.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseChatService _chatService = FirebaseChatService();
  List<UserModel> chatList = [];

  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  /// Load chat list for the current user
  Future<void> loadChatList() async {
    if (currentUserId.isEmpty) return;
    chatList = await _chatService.getChatList(currentUserId);
    notifyListeners();
  }

  /// Get messages with a specific user
  Stream<List<MessageModel>> messagesWith(String otherUserId) {
    return _chatService.getMessages(otherUserId);
  }

  /// Send a text message
  Future<void> sendText({
    required String receiverId,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUserId,
      receiverId: receiverId,
      text: text,
      timestamp: DateTime.now(),
      type: 'text',
      isSeen: false,
    );
    await _chatService.sendMessage(msg);
    await loadChatList(); // refresh chat list after sending
  }

  /// Send an image message
  Future<void> sendImage(String receiverId, String imagePath) async {
    await _chatService.sendImage(currentUserId, receiverId, imagePath);
    await loadChatList();
  }

  /// Send a location message
  Future<void> sendLocation(String receiverId, double lat, double lng) async {
    await _chatService.sendLocation(currentUserId, receiverId, lat, lng);
    await loadChatList();
  }
}
