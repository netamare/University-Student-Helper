import 'package:flutter/material.dart';

import '../services/hive_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _email;

  bool get isLoggedIn => _isLoggedIn;
  String? get email => _email;

  Future<void> load() async {
    final box = HiveService.box(HiveService.authBox);
    _isLoggedIn = box.get('isLoggedIn', defaultValue: false) as bool;
    _email = box.get('email') as String?;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (!_isValidEmail(email) || password.length < 6) return false;
    _isLoggedIn = true;
    _email = email.trim();
    final box = HiveService.box(HiveService.authBox);
    await box.put('isLoggedIn', true);
    await box.put('email', _email);
    notifyListeners();
    return true;
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (fullName.trim().isEmpty || !_isValidEmail(email) || password.length < 6) {
      return false;
    }
    return signIn(email: email, password: password);
  }

  Future<void> signOut() async {
    _isLoggedIn = false;
    await HiveService.box(HiveService.authBox).put('isLoggedIn', false);
    notifyListeners();
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
  }
}
