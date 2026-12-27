import 'package:material_ui/material_ui.dart';
import 'package:wordiva/app/wordiva_shell.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/screens/splash/wordiva_splash_screen.dart';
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
            nextBuilder: (_) => WordivaShell(controller: controller),
          ),
        );
      },
    );
  }
}
