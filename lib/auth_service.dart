
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _accountsKey = 'accounts';
  static const String _currentUserKey = 'currentUser';

  // Get all registered accounts.
  static Future<Map<String, dynamic>> _getAccounts() async {
    final prefs = await SharedPreferences.getInstance();

    final accountsJson = prefs.getString(_accountsKey);

    if (accountsJson == null) {
      return {};
    }

    return jsonDecode(accountsJson) as Map<String, dynamic>;
  }

  // Register a new account.
  static Future<void> register({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim();

    if (cleanUsername.isEmpty) {
      throw Exception('Username cannot be empty.');
    }

    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    final accounts = await _getAccounts();

    if (accounts.containsKey(cleanUsername)) {
      throw Exception('Username already exists.');
    }

    accounts[cleanUsername] = password;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts),
    );

    await prefs.setString(
      _currentUserKey,
      cleanUsername,
    );
  }

  // Login to an existing account.
  static Future<void> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim();

    if (cleanUsername.isEmpty) {
      throw Exception('Username cannot be empty.');
    }

    final accounts = await _getAccounts();

    if (!accounts.containsKey(cleanUsername)) {
      throw Exception('Account does not exist.');
    }

    if (accounts[cleanUsername] != password) {
      throw Exception('Incorrect password.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _currentUserKey,
      cleanUsername,
    );
  }

  // Get the currently logged-in user.
  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_currentUserKey);
  }

  // Logout without deleting the registered accounts.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_currentUserKey);
  }
}
