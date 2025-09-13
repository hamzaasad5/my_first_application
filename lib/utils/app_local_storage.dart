import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageKeys {
  LocalStorageKeys._();

  static const String userName = "user_name";
  static const String userProfilePic = "user_profile_pic";
  static const String userRole = "user_role";
  static const String userSpecialization = "user_specialization"; // ✅ New
}

class LocalStorage {
  static String? _cachedUserRole; // ✅ Cache role for sync access
  static String? _cachedUserName;
  static String? _cachedUserProfilePic;
  static String? _cachedUserSpecialization;

  /// Save user name
  static Future<bool> setUserName(String name) async {
    _cachedUserName = name;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    return await sp.setString(LocalStorageKeys.userName, name);
  }

  /// Get user name (async)
  static Future<String> getUserName() async {
    if (_cachedUserName != null) return _cachedUserName!;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    _cachedUserName = sp.getString(LocalStorageKeys.userName) ?? "";
    return _cachedUserName!;
  }

  /// Save user profile picture path or URL
  static Future<bool> setUserProfilePic(String imagePath) async {
    _cachedUserProfilePic = imagePath;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    return await sp.setString(LocalStorageKeys.userProfilePic, imagePath);
  }

  /// Get user profile picture (async)
  static Future<String> getUserProfilePic() async {
    if (_cachedUserProfilePic != null) return _cachedUserProfilePic!;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    _cachedUserProfilePic = sp.getString(LocalStorageKeys.userProfilePic) ?? "";
    return _cachedUserProfilePic!;
  }

  /// Save user role
  static Future<bool> setUserRole(String role) async {
    _cachedUserRole = role;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    return await sp.setString(LocalStorageKeys.userRole, role);
  }

  /// Get user role (async)
  static Future<String> getUserRole() async {
    if (_cachedUserRole != null) return _cachedUserRole!;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    _cachedUserRole = sp.getString(LocalStorageKeys.userRole) ?? "";
    return _cachedUserRole!;
  }

  /// ✅ Get user role (sync) - used for routing without async
  static String getUserRoleSync() {
    return _cachedUserRole ?? "";
  }

  /// ✅ Save specialization (Only for doctors)
  static Future<bool> setUserSpecialization(String specialization) async {
    _cachedUserSpecialization = specialization;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    return await sp.setString(LocalStorageKeys.userSpecialization, specialization);
  }

  /// ✅ Get specialization (async)
  static Future<String> getUserSpecialization() async {
    if (_cachedUserSpecialization != null) return _cachedUserSpecialization!;
    final SharedPreferences sp = await SharedPreferences.getInstance();
    _cachedUserSpecialization = sp.getString(LocalStorageKeys.userSpecialization) ?? "";
    return _cachedUserSpecialization!;
  }

  /// Clear user data (logout)
  static Future<bool> clearUserData() async {
    _cachedUserName = null;
    _cachedUserProfilePic = null;
    _cachedUserRole = null;
    _cachedUserSpecialization = null;

    final SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.remove(LocalStorageKeys.userName);
    await sp.remove(LocalStorageKeys.userProfilePic);
    await sp.remove(LocalStorageKeys.userRole);
    await sp.remove(LocalStorageKeys.userSpecialization);
    return true;
  }
}
