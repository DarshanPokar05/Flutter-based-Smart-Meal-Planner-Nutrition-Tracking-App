import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/meal.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // Called once at startup — restores session from SharedPreferences
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    final username = prefs.getString('username');
    if (userId != null && username != null) {
      _currentUser = AppUser(id: userId, username: username);
      notifyListeners();
    }
  }

  // Returns null on success, error message on failure
  Future<String?> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      return 'Please fill in all fields';
    }
    final row = await DBHelper.loginUser(username, password);
    if (row == null) return 'Invalid username or password';

    _currentUser =
        AppUser(id: row['id'] as int, username: row['username'] as String);
    await _saveSession();
    notifyListeners();
    return null;
  }

  // Returns null on success, error message on failure
  Future<String?> register(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      return 'Please fill in all fields';
    }
    if (password.length < 4) return 'Password must be at least 4 characters';
    final id = await DBHelper.registerUser(username, password);
    if (id == null) return 'Username already taken, try another';

    _currentUser = AppUser(id: id, username: username.trim());
    await _saveSession();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('username');
    notifyListeners();
  }

  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', _currentUser!.id);
    await prefs.setString('username', _currentUser!.username);
  }
}
