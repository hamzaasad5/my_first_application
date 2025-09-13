import 'package:flutter/material.dart';

class BookingProvider with ChangeNotifier {
  // Core fields
  String? _name;
  String? _phone;
  String? _details;
  DateTime? _selectedDate;
  bool _isLoading = false;
  String? _errorMessage;

  // Extra fields
  String? _email;
  String? _location;
  String? _serviceType;
  int _peopleCount = 1;

  // Getters
  String? get name => _name;
  String? get phone => _phone;
  String? get details => _details;
  DateTime? get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get email => _email;
  String? get location => _location;
  String? get serviceType => _serviceType;
  int get peopleCount => _peopleCount;

  // Setters
  void setName(String name) { _name = name; notifyListeners(); }
  void setPhone(String phone) { _phone = phone; notifyListeners(); }
  void setDetails(String details) { _details = details; notifyListeners(); }
  void setSelectedDate(DateTime selectedDate) { _selectedDate = selectedDate; notifyListeners(); }
  void setLoading(bool isLoading) { _isLoading = isLoading; notifyListeners(); }
  void setErrorMessage(String? errorMessage) { _errorMessage = errorMessage; notifyListeners(); }
  void setEmail(String email) { _email = email; notifyListeners(); }
  void setLocation(String location) { _location = location; notifyListeners(); }
  void setServiceType(String serviceType) { _serviceType = serviceType; notifyListeners(); }
  void setPeopleCount(int count) { _peopleCount = count; notifyListeners(); }

  // Submit booking
  Future<bool> submitBooking() async {
    if ((_name == null || _name!.trim().isEmpty) ||
        (_phone == null || _phone!.trim().isEmpty) ||
        _selectedDate == null ||
        (_serviceType == null || _serviceType!.trim().isEmpty)) {
      setErrorMessage("Please fill all required fields (name, phone, service & date).");
      return false;
    }

    if (_email != null && _email!.isNotEmpty) {
      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
      if (!emailRegex.hasMatch(_email!.trim())) {
        setErrorMessage("Please enter a valid email address.");
        return false;
      }
    }

    setLoading(true);
    setErrorMessage(null);

    try {
      await Future.delayed(const Duration(seconds: 2));
      final success = true;

      setLoading(false);
      if (success) {
        _clearForm();
        return true;
      }
    } catch (e) {
      setLoading(false);
      setErrorMessage("An error occurred: ${e.toString()}");
      return false;
    }
  }

  // Helpers
  void _clearForm() {
    _name = null;
    _phone = null;
    _details = null;
    _selectedDate = null;
    _email = null;
    _location = null;
    _serviceType = null;
    _peopleCount = 1;
    _errorMessage = null;
    notifyListeners();
  }
}
