import 'package:material_ui/material_ui.dart';
import 'package:wordiva/screens/practice/practice_screen.dart';
import 'package:wordiva/screens/today/daily_word_screen.dart';
import 'package:wordiva/screens/progress/progress_screen.dart';
import 'package:wordiva/screens/speak/speak_screen.dart';
import 'package:wordiva/screens/today/today_screen.dart';
import 'package:wordiva/screens/vocabulary/vocabulary_screen.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/wordiva_logo.dart';

/// Responsive Material 3 navigation shell adapting cleanly between
/// mobile `NavigationBar` and wide-screen `NavigationRail`.
class WordivaShell extends StatefulWidget {
  const WordivaShell({super.key, required this.controller});

  final WordivaController controller;

  @override
  State<WordivaShell> createState() => _WordivaShellState();
}

class _WordivaShellState extends State<WordivaShell> {
  int _tabIndex = 0;
  final ValueNotifier<VocabularyStudyMode> _vocabMode =
      ValueNotifier<VocabularyStudyMode>(VocabularyStudyMode.browse);

  @override
  void dispose() {
    _vocabMode.dispose();
    super.dispose();
  }

  void _cycleThemeMode() {
    final next = switch (widget.controller.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    widget.controller.setThemeMode(next);
  }

  IconData _themeIcon(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => Icons.brightness_auto_rounded,
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    const destinations = [
      (
        label: 'Today',
        icon: Icons.wb_sunny_outlined,
        selectedIcon: Icons.wb_sunny_rounded,
      ),
      (
        label: 'Words',
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
      ),
      (
        label: 'Speak',
        icon: Icons.forum_outlined,
        selectedIcon: Icons.forum_rounded,
      ),
      (
        label: 'Practice',
        icon: Icons.bolt_outlined,
        selectedIcon: Icons.bolt_rounded,
      ),
      (
        label: 'Progress',
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights_rounded,
      ),
    ];

    final pages = [
      TodayScreen(
        controller: widget.controller,
        onStartFlashcards: () {
          _vocabMode.value = VocabularyStudyMode.flashcards;
          setState(() => _tabIndex = 1);
        },
        onBrowseWords: () {
          _vocabMode.value = VocabularyStudyMode.browse;
          setState(() => _tabIndex = 1);
        },
        onOpenSpeakTab: () => setState(() => _tabIndex = 2),
        onOpenDailyWord: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DailyWordScreen(controller: widget.controller),
            ),
          );
        },
      ),
      VocabularyScreen(controller: widget.controller, modeNotifier: _vocabMode),
      SpeakScreen(controller: widget.controller),
      PracticeScreen(controller: widget.controller),
      ProgressScreen(controller: widget.controller),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 720;
        final extendedRail = constraints.maxWidth >= 1040;

        if (!useRail) {
          return Scaffold(
            appBar: AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const WordivaLogo(size: 32),
                  const SizedBox(width: 10),
                  const Text('Wordiva'),
                ],
              ),
              actions: [
                ListenableBuilder(
                  listenable: widget.controller,
                  builder: (context, _) {
                    final mode = widget.controller.themeMode;
                    return IconButton(
                      tooltip: 'Theme: ${mode.name}',
                      onPressed: _cycleThemeMode,
                      icon: Icon(_themeIcon(mode)),
                    );
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: IndexedStack(index: _tabIndex, children: pages),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (index) =>
                  setState(() => _tabIndex = index),
              destinations: destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                extended: extendedRail,
                selectedIndex: _tabIndex,
                onDestinationSelected: (index) =>
                    setState(() => _tabIndex = index),
                leading: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const WordivaLogo(size: 36),
                      if (extendedRail) ...[
                        const SizedBox(width: 10),
                        Text(
                          'Wordiva',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ListenableBuilder(
                        listenable: widget.controller,
                        builder: (context, _) {
                          final mode = widget.controller.themeMode;
                          return IconButton.filledTonal(
                            tooltip: 'Theme: ${mode.name}',
                            onPressed: _cycleThemeMode,
                            icon: Icon(_themeIcon(mode)),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                destinations: destinations
                    .map(
                      (d) => NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ),
                    )
                    .toList(),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: IndexedStack(index: _tabIndex, children: pages),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
