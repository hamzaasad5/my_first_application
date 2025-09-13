import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import 'firebase_storage_service.dart';

class FirebaseChatService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _storageService = FirebaseStorageService();

  String get currentUserId => _auth.currentUser?.uid ?? '';

  /// Always use the same chatId for two users
  String getChatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  Stream<List<MessageModel>> getMessages(String otherUserId) {
    String chatId = getChatId(currentUserId, otherUserId);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }

  Future<void> sendMessage(MessageModel message) async {
    String chatId = getChatId(message.senderId, message.receiverId);

    final docRef = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(message.id);

    await docRef.set(message.toMap());

    // Update chat metadata for both users
    await _updateChatMetadata(message);
  }

  Future<void> _updateChatMetadata(MessageModel message) async {
    String chatId = getChatId(message.senderId, message.receiverId);

    // Update last message in chat doc
    await _firestore.collection('chats').doc(chatId).set({
      'participants': [message.senderId, message.receiverId],
      'lastMessage': message.type == 'text' ? message.text : message.type,
      'lastMessageTime': message.timestamp,
    }, SetOptions(merge: true));

    // Add chatId to both users' chat lists
    for (String uid in [message.senderId, message.receiverId]) {
      await _firestore.collection('users').doc(uid).set({
        'chats': FieldValue.arrayUnion([chatId]),
      }, SetOptions(merge: true));
    }
  }

  Future<void> sendImage(String senderId, String receiverId, String imagePath) async {
    final url = await _storageService.uploadImage(imagePath);
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      text: url,
      type: 'image',
      timestamp: DateTime.now(),
      isSeen: false,
    );
    await sendMessage(msg);
  }

  Future<void> sendLocation(String senderId, String receiverId, double lat, double lng) async {
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      text: '$lat,$lng',
      type: 'location',
      timestamp: DateTime.now(),
      isSeen: false,
    );
    await sendMessage(msg);
  }

  /// Only get users who are in a chat with this user
  Future<List<UserModel>> getChatList(String userId) async {
    // Fetch chatIds for this user
    final userDoc = await _firestore.collection('users').doc(userId).get();
    List<String> chatIds = List<String>.from(userDoc.data()?['chats'] ?? []);

    if (chatIds.isEmpty) return [];

    // Find the other user IDs
    Set<String> otherUserIds = {};
    for (String chatId in chatIds) {
      List<String> parts = chatId.split('_');
      String otherId = parts.firstWhere((id) => id != userId);
      otherUserIds.add(otherId);
    }

    // Fetch those users
    final snapshot = await _firestore
        .collection('users')
        .where('uid', whereIn: otherUserIds.toList())
        .get();

    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
  }
}
