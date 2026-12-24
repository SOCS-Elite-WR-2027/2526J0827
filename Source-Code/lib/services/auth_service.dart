import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:wordiva/models/user_profile.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PasswordHasher {
  static const iterations = 100000;

  static String derive(
    String password,
    String salt, {
    int iterations = PasswordHasher.iterations,
  }) {
    if (iterations < 1) {
      throw ArgumentError.value(iterations, 'iterations', 'Must be positive.');
    }
    final hmac = Hmac(sha256, utf8.encode(password));
    var u = hmac.convert([...utf8.encode(salt), 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return base64.encode(result);
  }
}

abstract class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureStore implements SecureStore {
  FlutterSecureStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemorySecureStore implements SecureStore {
  final Map<String, String> _data = {};
  @override
  Future<String?> read(String key) async => _data[key];
  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }
}

class AuthService {
  AuthService({SecureStore? secureStore})
      : _secure = secureStore ?? FlutterSecureStore();

  final SecureStore _secure;
  static const _usersKey = 'wordiva_users_v1';
  static const _sessionKey = 'wordiva_session_email_v1';
  static const _rememberKey = 'wordiva_remember_me_v1';
  static const _resetKeyPrefix = 'wordiva_reset_';
  static const _pbkdf2Iterations = 100000;

  Future<List<_StoredUser>> _loadUsers() async {
    final raw = await _secure.read(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const AuthException('Stored account data is invalid.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(_StoredUser.fromJson)
        .toList();
  }

  Future<void> _saveUsers(List<_StoredUser> users) async {
    await _secure.write(
      _usersKey,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _hashPassword(
    String password,
    String salt, {
    String algorithm = 'pbkdf2-sha256',
  }) {
    return switch (algorithm) {
      'sha256' => sha256.convert(utf8.encode('$salt::$password')).toString(),
      'pbkdf2' => _legacyPbkdf2(password, salt),
      'pbkdf2-sha256' => PasswordHasher.derive(password, salt),
      _ => throw const AuthException('Unsupported password hash format.'),
    };
  }

  String _legacyPbkdf2(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(salt));
    final passwordBytes = utf8.encode(password);
    final block = Uint8List.fromList(
      hmac.convert([...passwordBytes, 0, 0, 0, 1]).bytes,
    );
    final u = List<int>.from(block);
    for (var i = 1; i < _pbkdf2Iterations; i++) {
      final next = hmac.convert(u).bytes;
      for (var j = 0; j < block.length; j++) {
        block[j] ^= next[j];
      }
      u
        ..setAll(0, next)
        ..length = next.length;
    }
    return base64.encode(block);
  }

  String _makeSalt() {
    final rand = Random.secure();
    final values = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64Url.encode(values);
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final name = fullName.trim();
    final normalized = _normalizeEmail(email);
    if (name.length < 2) throw const AuthException('Enter your full name.');
    if (!_isValidEmail(normalized)) {
      throw const AuthException('Enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
    final users = await _loadUsers();
    if (users.any((u) => u.email == normalized)) {
      throw const AuthException('An account with this email already exists.');
    }
    final salt = _makeSalt();
    final user = _StoredUser(
      profile: UserProfile(
        id: _newId(),
        fullName: name,
        email: normalized,
        createdAt: DateTime.now(),
      ),
      passwordHash: _hashPassword(password, salt),
      salt: salt,
      algorithm: 'pbkdf2-sha256',
    );
    users.add(user);
    await _saveUsers(users);
    return user.profile;
  }

  Future<UserProfile> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final normalized = _normalizeEmail(email);
    final users = await _loadUsers();
    final index = users.indexWhere((u) => u.email == normalized);
    if (index < 0) {
      throw const AuthException('No account found for this email.');
    }
    final user = users[index];
    final hash = _hashPassword(
      password,
      user.salt,
      algorithm: user.algorithm,
    );
    if (hash != user.passwordHash) {
      throw const AuthException('Incorrect password.');
    }
    if (user.algorithm != 'pbkdf2-sha256') {
      final salt = _makeSalt();
      users[index] = user.copyWith(
        passwordHash: _hashPassword(password, salt),
        salt: salt,
        algorithm: 'pbkdf2-sha256',
      );
      await _saveUsers(users);
    }
    await _secure.write(_rememberKey, rememberMe.toString());
    if (rememberMe) {
      await _secure.write(_sessionKey, normalized);
    } else {
      await _secure.delete(_sessionKey);
    }
    return user.profile;
  }

  Future<void> logout() async {
    await _secure.delete(_sessionKey);
  }

  Future<bool> getRememberMe() async {
    return (await _secure.read(_rememberKey)) == 'true';
  }

  Future<UserProfile?> currentUser() async {
    if (!await getRememberMe()) return null;
    final email = await _secure.read(_sessionKey);
    if (email == null || email.isEmpty) return null;
    final users = await _loadUsers();
    for (final user in users) {
      if (user.email == email) return user.profile;
    }
    return null;
  }

  Future<String> createPasswordResetToken(String email) async {
    final normalized = _normalizeEmail(email);
    final users = await _loadUsers();
    if (!users.any((u) => u.email == normalized)) {
      throw const AuthException('No account found for this email.');
    }
    final code = (100000 + Random.secure().nextInt(900000)).toString();
    final payload = jsonEncode({
      'code': code,
      'expiresAt': DateTime.now().add(const Duration(minutes: 15)).toIso8601String(),
    });
    await _secure.write('$_resetKeyPrefix$normalized', payload);
    return code;
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final normalized = _normalizeEmail(email);
    if (newPassword.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
    final raw = await _secure.read('$_resetKeyPrefix$normalized');
    if (raw == null) {
      throw const AuthException('Request a password reset code first.');
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Reset code data is invalid.');
    }
    final storedCode = decoded['code'] as String? ?? '';
    final expiresAt = DateTime.tryParse(decoded['expiresAt'] as String? ?? '');
    if (expiresAt == null || DateTime.now().isAfter(expiresAt)) {
      await _secure.delete('$_resetKeyPrefix$normalized');
      throw const AuthException('This reset code has expired. Request a new one.');
    }
    if (code.trim() != storedCode) {
      throw const AuthException('Incorrect reset code.');
    }
    final users = await _loadUsers();
    final index = users.indexWhere((u) => u.email == normalized);
    if (index < 0) {
      throw const AuthException('No account found for this email.');
    }
    final salt = _makeSalt();
    users[index] = users[index].copyWith(
      passwordHash: _hashPassword(newPassword, salt),
      salt: salt,
      algorithm: 'pbkdf2-sha256',
    );
    await _saveUsers(users);
    await _secure.delete('$_resetKeyPrefix$normalized');
  }

  Future<void> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    final normalized = _normalizeEmail(email);
    if (newPassword.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
    final users = await _loadUsers();
    final index = users.indexWhere((u) => u.email == normalized);
    if (index < 0) throw const AuthException('Account not found.');
    final user = users[index];
    if (_hashPassword(
          currentPassword,
          user.salt,
          algorithm: user.algorithm,
        ) !=
        user.passwordHash) {
      throw const AuthException('Current password is incorrect.');
    }
    final salt = _makeSalt();
    users[index] = user.copyWith(
      passwordHash: _hashPassword(newPassword, salt),
      salt: salt,
      algorithm: 'pbkdf2-sha256',
    );
    await _saveUsers(users);
  }

  Future<UserProfile> signInWithGoogle() async {
    throw const AuthException(
      'Google Sign-In is not configured. Add Firebase/Google Sign-In setup to enable it.',
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }
}

class _StoredUser {
  const _StoredUser({
    required this.profile,
    required this.passwordHash,
    required this.salt,
    this.algorithm = 'pbkdf2',
  });
  final UserProfile profile;
  final String passwordHash;
  final String salt;
  final String algorithm;
  String get email => profile.email;

  _StoredUser copyWith({
    String? passwordHash,
    String? salt,
    String? algorithm,
    UserProfile? profile,
  }) =>
      _StoredUser(
        profile: profile ?? this.profile,
        passwordHash: passwordHash ?? this.passwordHash,
        salt: salt ?? this.salt,
        algorithm: algorithm ?? this.algorithm,
      );

  Map<String, dynamic> toJson() => {
        'profile': profile.toJson(),
        'passwordHash': passwordHash,
        'salt': salt,
        'algorithm': algorithm,
      };

  factory _StoredUser.fromJson(Map<String, dynamic> json) => _StoredUser(
        profile: UserProfile.fromJson(
          (json['profile'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        passwordHash: json['passwordHash'] as String? ?? '',
        salt: json['salt'] as String? ?? '',
        algorithm: json['algorithm'] as String? ?? 'sha256',
      );
}
