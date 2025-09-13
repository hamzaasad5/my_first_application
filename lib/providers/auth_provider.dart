import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../utils/app_local_storage.dart';

class MyAuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;

  String _userName = "";
  String _profileImageUrl = "";
  String _userRole = "";
  String _specialization = "";

  String get userName => _userName;
  String get profileImageUrl => _profileImageUrl;
  String get userRole => _userRole;
  String get specialization => _specialization;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
  /// ✅ Sign up user
  Future<String> signupUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? specialization,
    File? imageFile,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? currentUser = userCredential.user;
      String imageUrl = "";

      if (imageFile != null && currentUser != null) {
        imageUrl = await uploadImageToStorage(imageFile, currentUser.uid);
      }

      if (currentUser != null) {
        await currentUser.updateDisplayName(name);
        if (imageUrl.isNotEmpty) {
          await currentUser.updatePhotoURL(imageUrl);
        }
      }

      Map<String, dynamic> userData = {
        'uid': currentUser!.uid,
        'name': name,
        'email': email,
        'role': role.toLowerCase(),
        'photoUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };

      if (role.toLowerCase() == "doctor" && specialization != null && specialization.isNotEmpty) {
        userData['specialization'] = specialization;
      }

      await _firestore.collection('users').doc(currentUser.uid).set(userData);

      // Save locally
      _userName = name;
      _profileImageUrl = imageUrl;
      _userRole = role.toLowerCase();
      _specialization = specialization ?? "";

      await LocalStorage.setUserName(_userName);
      await LocalStorage.setUserProfilePic(_profileImageUrl);
      await LocalStorage.setUserRole(_userRole);
      if (_specialization.isNotEmpty) {
        await LocalStorage.setUserSpecialization(_specialization);
      }

      isLoading = false;
      notifyListeners();

      return "success";
    } catch (e) {
      isLoading = false;
      notifyListeners();
      return "Signup failed: ${e.toString()}";
    }
  }

  /// ✅ Upload image to Firebase Storage
  Future<String> uploadImageToStorage(File imageFile, String userId) async {
    try {
      if (!await imageFile.exists()) {
        throw Exception("File not found: ${imageFile.path}");
      }

      String uniqueFileId = const Uuid().v4();
      String filePath = 'profile_pics/$userId-$uniqueFileId.jpg';

      Reference ref = _storage.ref().child(filePath);
      UploadTask uploadTask = ref.putFile(imageFile);

      TaskSnapshot snapshot = await uploadTask.whenComplete(() {});
      if (snapshot.state == TaskState.success) {
        return await snapshot.ref.getDownloadURL();
      } else {
        throw Exception("Upload failed.");
      }
    } catch (e) {
      return "";
    }
  }

  /// ✅ Login user
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      return "Email or password cannot be empty";
    }

    try {
      isLoading = true;
      notifyListeners();

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? currentUser = userCredential.user;

      if (currentUser != null) {
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(currentUser.uid).get();

        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;

          _userName = data['name'] ?? "Unknown";
          _profileImageUrl = data['photoUrl'] ?? "";
          _userRole = (data['role'] ?? "").toString().toLowerCase();
          _specialization = data.containsKey('specialization')
              ? (data['specialization'] ?? "")
              : "";

          // Save locally
          await LocalStorage.setUserName(_userName);
          await LocalStorage.setUserProfilePic(_profileImageUrl);
          await LocalStorage.setUserRole(_userRole);
          if (_specialization.isNotEmpty) {
            await LocalStorage.setUserSpecialization(_specialization);
          }

          isLoading = false;
          notifyListeners();

          return "success";
        } else {
          isLoading = false;
          notifyListeners();
          return "User data not found.";
        }
      } else {
        isLoading = false;
        notifyListeners();
        return "User is null.";
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      return "Login failed: ${e.toString()}";
    }
  }

  /// ✅ Load user data from local storage
  Future<void> loadUserFromLocal() async {
    _userName = await LocalStorage.getUserName() ?? "";
    _profileImageUrl = await LocalStorage.getUserProfilePic() ?? "";
    _userRole = await LocalStorage.getUserRole() ?? "";
    _specialization = await LocalStorage.getUserSpecialization() ?? "";
    notifyListeners();
  }
}
