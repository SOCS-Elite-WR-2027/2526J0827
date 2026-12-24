import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/providers/auth_provider.dart';
import 'package:wordiva/providers/settings_provider.dart';
import 'package:wordiva/screens/auth/login_screen.dart';
import 'package:wordiva/screens/root_shell.dart';
import 'package:wordiva/services/auth_service.dart';
import 'package:wordiva/widgets/brand_mark.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows Wordiva branding and navigates to topic learning', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider(AuthService(secureStore: MemorySecureStore()));
    // seed logged in user by bypassing initialize
    await auth.register(
      fullName: 'Test User',
      email: 'test@example.com',
      password: 'secret123',
    );
    await auth.login(
      email: 'test@example.com',
      password: 'secret123',
      rememberMe: true,
    );

    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ],
        child: MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF5B55C8),
            ),
          ),
          home: const RootShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wordiva'), findsWidgets);
    expect(find.textContaining('Welcome,'), findsOneWidget);
    final wideHomeMark = find.byWidgetPredicate(
      (widget) => widget is WordivaMark && widget.size == 64,
    );
    expect(wideHomeMark, findsOneWidget);
    expect(tester.getSize(wideHomeMark).width, 64);

    tester.view.physicalSize = const Size(390, 1200);
    await tester.pumpAndSettle();
    final phoneHomeMark = find.byWidgetPredicate(
      (widget) => widget is WordivaMark && widget.size == 56,
    );
    expect(phoneHomeMark, findsOneWidget);
    expect(tester.getSize(phoneHomeMark).width, 56);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(800, 1200);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Learn by topic'), findsOneWidget);
    expect(find.text('Daily Life'), findsOneWidget);

    await tester.tap(find.text('Communication').first);
    await tester.pumpAndSettle();
    expect(find.text('English Communication'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary Quiz'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved & History'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(settings.themeMode, ThemeMode.dark);
  });

  testWidgets('supports responsive signup and login flows', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider(AuthService(secureStore: MemorySecureStore()));
    await auth.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: auth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Join Wordiva'), findsOneWidget);

    final signupFields = find.byType(TextFormField);
    await tester.enterText(signupFields.at(0), 'Sam Learner');
    await tester.enterText(signupFields.at(1), 'sam@example.com');
    await tester.enterText(signupFields.at(2), 'vocabulary123');
    await tester.enterText(signupFields.at(3), 'vocabulary123');
    final signupButton = find.widgetWithText(FilledButton, 'Create account');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(signupButton);
    await tester.tap(signupButton);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'sam@example.com');
    await tester.enterText(loginFields.at(1), 'vocabulary123');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(auth.isLoggedIn, isTrue);
    expect(auth.user?.fullName, 'Sam Learner');
    expect(tester.takeException(), isNull);
  });
}
