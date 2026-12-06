import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// MOCK authentication: accounts live in local storage only.
/// Passwords are stored in clear text, which is fine for a prototype but
/// must be replaced by a real backend (Firebase, Supabase...) later.
/// Keep the same public methods and nothing else in the app changes.
class AuthService {
  static const _usersKey = 'mock_users';
  static const _sessionKey = 'mock_session_email';

  Map<String, dynamic> _readUsers(SharedPreferences p) {
    final raw = p.getString(_usersKey);
    return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<AppUser?> currentUser() async {
    final p = await SharedPreferences.getInstance();
    final email = p.getString(_sessionKey);
    if (email == null) return null;
    final u = _readUsers(p)[email] as Map<String, dynamic>?;
    if (u == null) return null;
    return AppUser(name: u['name'] as String, email: email);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final p = await SharedPreferences.getInstance();
    final users = _readUsers(p);
    final key = email.trim().toLowerCase();
    if (users.containsKey(key)) {
      throw AuthException('An account with this email already exists.');
    }
    users[key] = {'name': name.trim(), 'password': password};
    await p.setString(_usersKey, jsonEncode(users));
    await p.setString(_sessionKey, key);
    return AppUser(name: name.trim(), email: key);
  }

  Future<AppUser> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final p = await SharedPreferences.getInstance();
    final key = email.trim().toLowerCase();
    final u = _readUsers(p)[key] as Map<String, dynamic>?;
    if (u == null || u['password'] != password) {
      throw AuthException('Wrong email or password.');
    }
    await p.setString(_sessionKey, key);
    return AppUser(name: u['name'] as String, email: key);
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_sessionKey);
  }
}
