import 'package:flutter/foundation.dart';
import 'dart:convert';

class UserProfileProvider with ChangeNotifier {
  String _firstName = '';
  String _lastName = '';
  String? _profileImageBase64; // Base64 для веб

  String get firstName => _firstName;
  String get lastName => _lastName;
  String? get profileImageBase64 => _profileImageBase64;
  
  String get fullName {
    if (_firstName.isEmpty && _lastName.isEmpty) return '';
    return '$_firstName $_lastName'.trim();
  }

  bool get hasProfile => _firstName.isNotEmpty || _lastName.isNotEmpty;

  void updateProfile({
    String? firstName,
    String? lastName,
    String? profileImageBase64,
  }) {
    if (firstName != null) _firstName = firstName;
    if (lastName != null) _lastName = lastName;
    if (profileImageBase64 != null) {
      _profileImageBase64 = profileImageBase64;
    }
    notifyListeners();
  }

  void clearProfile() {
    _firstName = '';
    _lastName = '';
    _profileImageBase64 = null;
    notifyListeners();
  }
}



