import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wordiva/providers/auth_provider.dart';
import 'package:wordiva/screens/home_dashboard_screen.dart';
import 'package:wordiva/screens/learn_screen.dart';
import 'package:wordiva/screens/quiz_screen.dart';
import 'package:wordiva/screens/saved_screen.dart';
import 'package:wordiva/screens/settings_screen.dart';
import 'package:wordiva/widgets/brand_mark.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  final _searchSeed = ValueNotifier<String?>(null);
  final _focusSearchSignal = ValueNotifier<int>(0);
  final _quizTopic = ValueNotifier<String?>(null);
  final _dataRevision = ValueNotifier<int>(0);

  void _goToSearch(String word) {
    _searchSeed.value = word;
    setState(() => _index = 0);
  }

  void _focusSearch() {
    _focusSearchSignal.value++;
    setState(() => _index = 0);
  }

  void _practiceTopic(String topic) {
    _quizTopic.value = topic;
    setState(() => _index = 2);
  }

  @override
  void dispose() {
    _searchSeed.dispose();
    _focusSearchSignal.dispose();
    _quizTopic.dispose();
    _dataRevision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pages = [
      HomeDashboardScreen(
        searchSeed: _searchSeed,
        onOpenWord: _goToSearch,
        onNavigateTab: (i) => setState(() => _index = i),
        onFocusSearch: _focusSearch,
        focusSearchSignal: _focusSearchSignal,
        dataRevision: _dataRevision,
      ),
      LearnScreen(onOpenWord: _goToSearch, onPracticeTopic: _practiceTopic),
      QuizScreen(topicNotifier: _quizTopic),
      SavedScreen(
        onOpenWord: _goToSearch,
        dataRevision: _dataRevision,
      ),
      const SettingsScreen(),
    ];
    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.auto_stories_outlined),
        selectedIcon: Icon(Icons.auto_stories_rounded),
        label: 'Learn',
      ),
      NavigationDestination(
        icon: Icon(Icons.quiz_outlined),
        selectedIcon: Icon(Icons.quiz_rounded),
        label: 'Quiz',
      ),
      NavigationDestination(
        icon: Icon(Icons.bookmark_border_rounded),
        selectedIcon: Icon(Icons.bookmark_rounded),
        label: 'Saved',
      ),
      NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings_rounded),
        label: 'Settings',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const WordivaMark(size: 34),
            const SizedBox(width: 10),
            Text(
              'Wordiva',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
          ],
        ),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  'Hi, ${user.fullName.split(' ').first}',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ),
            ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.auto_stories_outlined),
                  selectedIcon: Icon(Icons.auto_stories_rounded),
                  label: Text('Learn'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.quiz_outlined),
                  selectedIcon: Icon(Icons.quiz_rounded),
                  label: Text('Quiz'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bookmark_border_rounded),
                  selectedIcon: Icon(Icons.bookmark_rounded),
                  label: Text('Saved'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: Text('Settings'),
                ),
              ],
            ),
          if (wide) const VerticalDivider(width: 1),
          Expanded(child: IndexedStack(index: _index, children: pages)),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: destinations,
            ),
    );
  }
}
