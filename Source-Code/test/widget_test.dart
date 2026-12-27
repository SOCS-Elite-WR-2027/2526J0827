import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/app/wordiva_app.dart';
import 'package:wordiva/services/auth_service.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/state/wordiva_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Wordiva launches to branded splash and login page', (tester) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    await tester.pumpWidget(WordivaApp(controller: controller));
    await tester.pump();

    expect(find.text('Wordiva'), findsWidgets);
    expect(find.text('Learn English. Speak with confidence.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Wordiva restores an existing session to the home shell', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final authService = AuthService();
    await authService.signUp(
      name: 'Ada Lovelace',
      email: 'ada@example.com',
      password: 'wordiva123',
    );
    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    await tester.pumpWidget(WordivaApp(controller: controller));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
  });
}
