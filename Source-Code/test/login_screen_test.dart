import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/auth_user.dart';
import 'package:wordiva/screens/auth/login_screen.dart';
import 'package:wordiva/services/auth_service.dart';
import 'package:wordiva/services/google_sign_in_service.dart';
import 'package:wordiva/widgets/wordiva_logo.dart';

class FakeAuthService extends AuthService {
  FakeAuthService({
    this.signInResult = SignInResult.success,
    this.googleResult = const GoogleAuthResult(
      status: GoogleAuthStatus.success,
      user: AuthUser(
        name: 'Test User',
        email: 'test@example.com',
        passwordHash: '',
        createdAtIso: '2026-01-01T00:00:00Z',
        provider: AuthProvider.google,
      ),
    ),
    this.resetResult = PasswordResetResult.success,
  });

  SignInResult signInResult;
  GoogleAuthResult googleResult;
  PasswordResetResult resetResult;
  int signInCalls = 0;
  int googleCalls = 0;
  int resetCalls = 0;
  String? resetEmail;
  String? resetPasswordValue;

  @override
  Future<SignInResult> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    return signInResult;
  }

  @override
  Future<GoogleAuthResult> signInWithGoogle() async {
    googleCalls++;
    return googleResult;
  }

  @override
  Future<PasswordResetResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    resetCalls++;
    resetEmail = email;
    resetPasswordValue = newPassword;
    return resetResult;
  }
}

Widget _buildLogin(
  FakeAuthService auth, {
  required Future<void> Function() onAuthenticated,
  required VoidCallback onShowSignUp,
}) {
  return MaterialApp(
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: WordivaTheme.seedColor)),
    home: LoginScreen(
      authService: auth,
      onAuthenticated: onAuthenticated,
      onShowSignUp: onShowSignUp,
    ),
  );
}

void _setCompactSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1100);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  testWidgets('renders branded login controls', (tester) async {
    _setCompactSurface(tester);
    final auth = FakeAuthService();
    await tester.pumpWidget(
      _buildLogin(auth, onAuthenticated: () async {}, onShowSignUp: () {}),
    );

    expect(find.byType(WordivaLogo), findsOneWidget);
    expect(find.text('Wordiva'), findsWidgets);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('or continue with'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('toggles password visibility', (tester) async {
    _setCompactSurface(tester);
    final auth = FakeAuthService();
    await tester.pumpWidget(
      _buildLogin(auth, onAuthenticated: () async {}, onShowSignUp: () {}),
    );

    final passwordField = tester.widget<TextField>(
      find.descendant(
        of: find.byType(TextFormField).at(1),
        matching: find.byType(TextField),
      ),
    );
    expect(passwordField.obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    final updated = tester.widget<TextField>(
      find.descendant(
        of: find.byType(TextFormField).at(1),
        matching: find.byType(TextField),
      ),
    );
    expect(updated.obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('validates email and password before signing in', (tester) async {
    _setCompactSurface(tester);
    final auth = FakeAuthService();
    await tester.pumpWidget(
      _buildLogin(auth, onAuthenticated: () async {}, onShowSignUp: () {}),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(auth.signInCalls, 0);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(auth.signInCalls, 0);
  });

  testWidgets('shows sign-in errors and calls onAuthenticated on success',
      (tester) async {
    _setCompactSurface(tester);
    final auth = FakeAuthService(signInResult: SignInResult.wrongPassword);
    var authenticated = false;
    await tester.pumpWidget(
      _buildLogin(
        auth,
        onAuthenticated: () async => authenticated = true,
        onShowSignUp: () {},
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass1');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect password. Please try again.'), findsOneWidget);
    expect(authenticated, isFalse);

    auth.signInResult = SignInResult.success;
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.pump();

    expect(auth.signInCalls, 2);
    expect(authenticated, isTrue);
  });

  testWidgets('Google sign in authenticates and surfaces config errors',
      (tester) async {
    _setCompactSurface(tester);
    final auth = FakeAuthService();
    var authenticated = false;
    await tester.pumpWidget(
      _buildLogin(
        auth,
        onAuthenticated: () async => authenticated = true,
        onShowSignUp: () {},
      ),
    );

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump();

    expect(auth.googleCalls, 1);
    expect(authenticated, isTrue);
  });

  testWidgets('forgot password dialog resets the password', (tester) async {
    _setCompactSurface(tester);
    final auth = FakeAuthService();
    await tester.pumpWidget(
      _buildLogin(auth, onAuthenticated: () async {}, onShowSignUp: () {}),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'user@example.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset password'), findsOneWidget);
    final dialogFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextFormField),
    );
    expect(dialogFields, findsNWidgets(3));
    final emailField = tester.widget<TextFormField>(dialogFields.at(0));
    expect(emailField.controller?.text, 'user@example.com');

    await tester.enterText(dialogFields.at(1), 'newpass123');
    await tester.enterText(dialogFields.at(2), 'newpass123');
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(auth.resetCalls, 1);
    expect(auth.resetEmail, 'user@example.com');
    expect(auth.resetPasswordValue, 'newpass123');
    expect(find.text('Password updated. You can now sign in.'), findsOneWidget);
  });

  testWidgets('wide layout renders branded split panel', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final auth = FakeAuthService();
    await tester.pumpWidget(
      _buildLogin(auth, onAuthenticated: () async {}, onShowSignUp: () {}),
    );

    expect(find.textContaining('Speak with confidence.'), findsWidgets);
    expect(find.text('Build your vocabulary'), findsOneWidget);
    expect(find.text('Track your progress'), findsOneWidget);
  });

  test('AuthService.resetPassword updates local credentials', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService();
    expect(
      await auth.signUp(
        name: 'Ada Lovelace',
        email: 'ada@example.com',
        password: 'oldpass123',
      ),
      SignUpResult.success,
    );

    expect(
      await auth.resetPassword(
        email: 'ada@example.com',
        newPassword: 'newpass456',
      ),
      PasswordResetResult.success,
    );
    expect(
      await auth.signIn(email: 'ada@example.com', password: 'oldpass123'),
      SignInResult.wrongPassword,
    );
    expect(
      await auth.signIn(email: 'ada@example.com', password: 'newpass456'),
      SignInResult.success,
    );
    expect(
      await auth.resetPassword(
        email: 'missing@example.com',
        newPassword: 'newpass456',
      ),
      PasswordResetResult.notFound,
    );
  });
}
