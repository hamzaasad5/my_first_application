class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String? lastMessage;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.lastMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'lastMessage': lastMessage,

    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      lastMessage: map['lastMessage'],
    );
  }
}
