import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfileProvider extends ChangeNotifier {
  String _userName = '';
  String _profileImageUrl = '';
  bool _isLoading = true;

  String get userName => _userName;
  String get profileImageUrl => _profileImageUrl;
  bool get isLoading => _isLoading;

  Future<void> fetchUserData() async {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _userName = "No user is currently logged in.";
      _profileImageUrl = '';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users') // Replace with your collection name
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        _userName = userDoc['name'] ?? 'No Name'; // Replace with your field name
        _profileImageUrl = userDoc['profileImage'] ?? ''; // Replace with your field name
      } else {
        _userName = "User data not found.";
        _profileImageUrl = '';
      }
    } catch (e) {
      _userName = "Error fetching data.";
      _profileImageUrl = '';
    }

    _isLoading = false;
    notifyListeners();
  }
}
