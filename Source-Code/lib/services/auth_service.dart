import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/models/auth_user.dart';
import 'package:wordiva/services/google_sign_in_service.dart';

enum SignUpResult { success, emailTaken, invalid }

enum SignInResult { success, notFound, wrongPassword, invalid }

enum PasswordResetResult { success, notFound, invalid, googleAccount }

class AuthService {
  AuthService({GoogleSignInService? googleSignInService})
    : _googleSignInService = googleSignInService ?? GoogleSignInService();

  final GoogleSignInService _googleSignInService;

  static const _usersKey = 'wordiva_auth_users_v1';
  static const _sessionKey = 'wordiva_auth_session_email_v1';
  static const _legacySeenKey = 'wordiva_auth_legacy_seen_v1';

  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  static bool isValidEmail(String value) {
    final email = AuthUser.normalizeEmail(value);
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  static String? validateName(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Name is required';
    if (name.length < 2) return 'Name is too short';
    return null;
  }

  static String? validateEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Email is required';
    if (!isValidEmail(email)) return 'Enter a valid email address';
    return null;
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Use letters and numbers';
    }
    return null;
  }

  static String? validateConfirmPassword(String password, String confirm) {
    if (confirm.isEmpty) return 'Confirm your password';
    if (password != confirm) return 'Passwords do not match';
    return null;
  }

  Future<List<AuthUser>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    return AuthUser.decodeUsers(prefs.getString(_usersKey));
  }

  Future<void> _saveUsers(List<AuthUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, AuthUser.encodeUsers(users));
  }

  Future<AuthUser?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null || email.isEmpty) return null;
    final users = await _loadUsers();
    for (final user in users) {
      if (user.email == email) return user;
    }
    await prefs.remove(_sessionKey);
    return null;
  }

  Future<bool> hasLegacySession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_legacySeenKey) ?? false;
  }

  Future<void> markLegacySessionSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_legacySeenKey, true);
  }

  Future<SignUpResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = AuthUser.normalizeEmail(email);
    if (validateName(cleanName) != null ||
        validateEmail(cleanEmail) != null ||
        validatePassword(password) != null) {
      return SignUpResult.invalid;
    }
    final users = await _loadUsers();
    final exists = users.any((u) => u.email == cleanEmail);
    if (exists) return SignUpResult.emailTaken;
    final user = AuthUser(
      name: cleanName,
      email: cleanEmail,
      passwordHash: hashPassword(password),
      createdAtIso: DateTime.now().toIso8601String(),
    );
    users.add(user);
    await _saveUsers(users);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, cleanEmail);
    await markLegacySessionSeen();
    return SignUpResult.success;
  }

  Future<SignInResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = AuthUser.normalizeEmail(email);
    if (validateEmail(cleanEmail) != null || password.isEmpty) {
      return SignInResult.invalid;
    }
    final users = await _loadUsers();
    AuthUser? user;
    for (final u in users) {
      if (u.email == cleanEmail) {
        user = u;
        break;
      }
    }
    if (user == null) return SignInResult.notFound;
    if (user.passwordHash != hashPassword(password)) {
      return SignInResult.wrongPassword;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, cleanEmail);
    await markLegacySessionSeen();
    return SignInResult.success;
  }

  Future<PasswordResetResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail = AuthUser.normalizeEmail(email);
    if (validateEmail(cleanEmail) != null ||
        validatePassword(newPassword) != null) {
      return PasswordResetResult.invalid;
    }
    final users = await _loadUsers();
    final index = users.indexWhere((u) => u.email == cleanEmail);
    if (index < 0) return PasswordResetResult.notFound;
    if (users[index].isGoogleUser) return PasswordResetResult.googleAccount;
    users[index] = AuthUser(
      name: users[index].name,
      email: users[index].email,
      passwordHash: hashPassword(newPassword),
      createdAtIso: users[index].createdAtIso,
      provider: users[index].provider,
      photoUrl: users[index].photoUrl,
      googleId: users[index].googleId,
    );
    await _saveUsers(users);
    return PasswordResetResult.success;
  }

  Future<GoogleAuthResult> signInWithGoogle() async {
    final result = await _googleSignInService.signIn();
    if (!result.isSuccess || result.user == null) return result;
    final user = result.user!;
    final users = await _loadUsers();
    final index = users.indexWhere((u) => u.email == user.email);
    if (index >= 0) {
      users[index] = user;
    } else {
      users.add(user);
    }
    await _saveUsers(users);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, user.email);
    await markLegacySessionSeen();
    return result;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
