import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';
import '../state/app_controller.dart';
import 'explore_screen.dart';
import 'practice_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';

/// Top-level scaffold hosting the 4-destination bottom NavigationBar.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _selectedIndex = 0;
  WordTopic? _exploreTopic;

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  void _openExploreTopic(WordTopic topic) {
    setState(() {
      _exploreTopic = topic;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      TodayScreen(
        controller: widget.controller,
        onOpenSettings: _openSettings,
        onSelectTopic: _openExploreTopic,
      ),
      ExploreScreen(
        controller: widget.controller,
        initialTopic: _exploreTopic,
      ),
      PracticeScreen(controller: widget.controller),
      SavedScreen(
        controller: widget.controller,
        onOpenSettings: _openSettings,
        onBrowseWords: () => setState(() => _selectedIndex = 1),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
