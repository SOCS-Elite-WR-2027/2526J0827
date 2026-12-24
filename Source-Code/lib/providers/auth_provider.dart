import 'package:flutter/foundation.dart';
import 'package:wordiva/models/user_profile.dart';
import 'package:wordiva/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;
  UserProfile? _user;
  bool _initializing = true;
  bool _busy = false;
  String? _error;

  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get initializing => _initializing;
  bool get busy => _busy;
  String? get error => _error;

  Future<void> initialize() async {
    _initializing = true;
    notifyListeners();
    try {
      _user = await _service.currentUser();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<bool> getRememberMe() => _service.getRememberMe();

  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    return _run(() async {
      _user = await _service.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
    });
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _run(() async {
      await _service.register(
        fullName: fullName,
        email: email,
        password: password,
      );
    });
  }

  Future<String?> requestPasswordReset(String email) async {
    String? code;
    final ok = await _run(() async {
      code = await _service.createPasswordResetToken(email);
    });
    return ok ? code : null;
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _run(
      () => _service.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    );
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = _user?.email;
    if (email == null) {
      _error = 'You must be logged in.';
      notifyListeners();
      return false;
    }
    return _run(
      () => _service.changePassword(
        email: email,
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> signInWithGoogle() async {
    return _run(() async {
      _user = await _service.signInWithGoogle();
    });
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _error = e is AuthException ? e.message : e.toString();
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
