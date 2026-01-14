import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import '../models/user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUsername = 'username';
  static const String _keyFullName = 'fullName';

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Register a new user
  Future<bool> register(String username, String password, String fullName) async {
    try {
      final user = User(
        username: username,
        password: password,
        fullName: fullName,
      );
      await _dbHelper.registerUser(user);
      return true;
    } catch (e) {
      print('Registration error: $e');
      return false;
    }
  }

  // Login user
  Future<bool> login(String username, String password) async {
    try {
      final user = await _dbHelper.loginUser(username, password);
      
      if (user != null) {
        // Save login session
        await _saveSession(user);
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  // Save session to SharedPreferences
  Future<void> _saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUsername, user.username);
    await prefs.setString(_keyFullName, user.fullName ?? '');
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Get current username
  Future<String?> getCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  // Get current user's full name
  Future<String?> getCurrentFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFullName);
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyFullName);
  }

  // Validate username (simple validation)
  bool validateUsername(String username) {
    if (username.isEmpty) return false;
    if (username.length < 3) return false;
    // Only alphanumeric and underscore
    return RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username);
  }

  // Validate password (simple validation)
  bool validatePassword(String password) {
    if (password.isEmpty) return false;
    if (password.length < 6) return false;
    return true;
  }
}
