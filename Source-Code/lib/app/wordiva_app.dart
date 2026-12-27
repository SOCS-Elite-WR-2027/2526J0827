import 'package:material_ui/material_ui.dart';
import 'package:wordiva/app/wordiva_shell.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/screens/auth/login_screen.dart';
import 'package:wordiva/screens/auth/signup_screen.dart';
import 'package:wordiva/screens/splash/wordiva_splash_screen.dart';
import 'package:wordiva/services/auth_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';

/// Root Material 3 application widget for Wordiva.
class WordivaApp extends StatelessWidget {
  const WordivaApp({
    super.key,
    required this.controller,
  });

  final WordivaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Wordiva',
          debugShowCheckedModeBanner: false,
          theme: WordivaTheme.light(),
          darkTheme: WordivaTheme.dark(),
          themeMode: controller.themeMode,
          home: WordivaSplashScreen(
            controller: controller,
            nextBuilder: (_) => _WordivaEntryScreen(controller: controller),
          ),
        );
      },
    );
  }
}

class _WordivaEntryScreen extends StatefulWidget {
  const _WordivaEntryScreen({required this.controller});

  final WordivaController controller;

  @override
  State<_WordivaEntryScreen> createState() => _WordivaEntryScreenState();
}

class _WordivaEntryScreenState extends State<_WordivaEntryScreen> {
  final _authService = AuthService();
  late Future<bool> _hasSession;
  bool _authenticated = false;
  bool _showSignUp = false;

  @override
  void initState() {
    super.initState();
    _hasSession = _checkSession();
  }

  Future<bool> _checkSession() async =>
      await _authService.currentUser() != null;

  void _retrySessionCheck() {
    setState(() => _hasSession = _checkSession());
  }

  Future<void> _onAuthenticated() async {
    if (mounted) setState(() => _authenticated = true);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasSession,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not check your sign-in status.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _retrySessionCheck,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (_authenticated || snapshot.data == true) {
          return WordivaShell(controller: widget.controller);
        }
        if (_showSignUp) {
          return SignUpScreen(
            authService: _authService,
            onAuthenticated: _onAuthenticated,
            onShowLogin: () => setState(() => _showSignUp = false),
          );
        }
        return LoginScreen(
          authService: _authService,
          onAuthenticated: _onAuthenticated,
          onShowSignUp: () => setState(() => _showSignUp = true),
        );
      },
    );
  }
}
