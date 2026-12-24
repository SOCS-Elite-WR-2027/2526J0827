import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'registers, authenticates, persists a remembered session, and logs out',
    () async {
      final service = AuthService(secureStore: MemorySecureStore());
      final profile = await service.register(
        fullName: 'Taylor Learner',
        email: 'Taylor@example.com',
        password: 'vocabulary123',
      );

      final signedIn = await service.login(
        email: 'taylor@example.com',
        password: 'vocabulary123',
        rememberMe: true,
      );

      expect(signedIn.id, profile.id);
      expect((await service.currentUser())?.email, 'taylor@example.com');
      expect(await service.getRememberMe(), isTrue);

      await service.logout();
      expect(await service.currentUser(), isNull);
    },
  );

  test('derives standard PBKDF2-HMAC-SHA256 password hashes', () {
    expect(
      base64.decode(PasswordHasher.derive('password', 'salt', iterations: 1)),
      orderedEquals([
        0x12, 0x0f, 0xb6, 0xcf, 0xfc, 0xf8, 0xb3, 0x2c,
        0x43, 0xe7, 0x22, 0x52, 0x56, 0xc4, 0xf8, 0x37,
        0xa8, 0x65, 0x48, 0xc9, 0x2c, 0xcc, 0x35, 0x48,
        0x08, 0x05, 0x98, 0x7c, 0xb7, 0x0b, 0xe1, 0x7b,
      ]),
    );
  });

  test('migrates accounts using the previous local hash format', () async {
    const salt = 'legacy-salt';
    const password = 'old-password';
    final store = _TestSecureStore()
      ..values['wordiva_users_v1'] = jsonEncode([
        {
          'profile': {
            'id': 'legacy-user',
            'fullName': 'Legacy Learner',
            'email': 'legacy@example.com',
            'createdAt': DateTime.utc(2024).toIso8601String(),
          },
          'passwordHash': _legacyPbkdf2(password, salt),
          'salt': salt,
          'algorithm': 'pbkdf2',
        },
      ]);
    final service = AuthService(secureStore: store);

    expect(
      (await service.login(
        email: 'legacy@example.com',
        password: password,
        rememberMe: false,
      )).id,
      'legacy-user',
    );
    final migrated = (jsonDecode(store.values['wordiva_users_v1']!) as List)
        .single as Map<String, dynamic>;
    expect(migrated['algorithm'], 'pbkdf2-sha256');
    expect(migrated['passwordHash'], isNot(_legacyPbkdf2(password, salt)));
    expect(
      (await service.login(
        email: 'legacy@example.com',
        password: password,
        rememberMe: false,
      )).id,
      'legacy-user',
    );
  });

  test(
    'rejects invalid passwords and supports a local reset-code flow',
    () async {
      final service = AuthService(secureStore: MemorySecureStore());
      await service.register(
        fullName: 'Alex Learner',
        email: 'alex@example.com',
        password: 'vocabulary123',
      );

      await expectLater(
        service.login(
          email: 'alex@example.com',
          password: 'incorrect123',
          rememberMe: false,
        ),
        throwsA(isA<AuthException>()),
      );

      final code = await service.createPasswordResetToken('alex@example.com');
      await service.resetPassword(
        email: 'alex@example.com',
        code: code,
        newPassword: 'newVocabulary123',
      );
      expect(
        (await service.login(
          email: 'alex@example.com',
          password: 'newVocabulary123',
          rememberMe: false,
        )).email,
        'alex@example.com',
      );
      await expectLater(
        service.login(
          email: 'alex@example.com',
          password: 'vocabulary123',
          rememberMe: false,
        ),
        throwsA(isA<AuthException>()),
      );
    },
  );
}

String _legacyPbkdf2(String password, String salt) {
  final hmac = Hmac(sha256, utf8.encode(salt));
  final passwordBytes = utf8.encode(password);
  final block = Uint8List.fromList(
    hmac.convert([...passwordBytes, 0, 0, 0, 1]).bytes,
  );
  var u = List<int>.from(block);
  for (var i = 1; i < 100000; i++) {
    final next = hmac.convert(u).bytes;
    for (var j = 0; j < block.length; j++) {
      block[j] ^= next[j];
    }
    u = next;
  }
  return base64.encode(block);
}

class _TestSecureStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
