import 'package:flutter/foundation.dart';
import '../data/models/app_user.dart';
import '../data/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  AuthProvider(this._service);

  AppUser? user;
  bool initializing = true;
  bool loading = false;
  String? error;

  Future<void> init() async {
    user = await _service.currentUser();
    initializing = false;
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password) =>
      _run(() => _service.register(name: name, email: email, password: password));

  Future<bool> login(String email, String password) =>
      _run(() => _service.login(email: email, password: password));

  Future<void> logout() async {
    await _service.logout();
    user = null;
    notifyListeners();
  }

  void clearError() {
    error = null;
  }

  Future<bool> _run(Future<AppUser> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await action();
      return true;
    } on AuthException catch (e) {
      error = e.message;
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
