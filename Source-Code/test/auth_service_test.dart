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
