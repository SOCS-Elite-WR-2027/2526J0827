import 'package:material_ui/material_ui.dart';

import '../screens/shell_screen.dart';
import '../state/app_controller.dart';
import 'theme.dart';

/// Root widget for the Wordiva application.
class WordivaApp extends StatefulWidget {
  const WordivaApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<WordivaApp> createState() => _WordivaAppState();
}

class _WordivaAppState extends State<WordivaApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AppController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Wordiva',
          debugShowCheckedModeBanner: false,
          theme: WordivaTheme.light(),
          darkTheme: WordivaTheme.dark(),
          themeMode: _controller.themeMode,
          home: ShellScreen(controller: _controller),
        );
      },
    );
  }
}
