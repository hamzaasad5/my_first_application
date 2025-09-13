
import 'package:flutter/material.dart';

class NavigationModel with ChangeNotifier {
  int _selectedIndex = 0;
  bool _isLoggedIn = false;

  int get selectedIndex => _selectedIndex;
  bool get isLoggedIn => _isLoggedIn;

  void setSelectedIndex(int index) {
    if (_selectedIndex != index) {
      _selectedIndex = index;
      notifyListeners();
    }
  }

  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logoutUser() {
    _isLoggedIn = false;
    print("User Logged out");
    notifyListeners();
  }
}
