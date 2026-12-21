import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';
import '../state/app_controller.dart';
import '../widgets/daily_word_card.dart';
import '../widgets/progress_summary_card.dart';
import '../widgets/word_list_tile.dart';
import 'quiz_session_screen.dart';
import 'word_detail_screen.dart';

/// Today dashboard showing the daily word, learner progress, and topic quick-links.
class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.onSelectTopic,
  });

  final AppController controller;
  final VoidCallback onOpenSettings;
  final ValueChanged<WordTopic> onSelectTopic;

  IconData _iconForTopic(WordTopic topic) {
    return switch (topic) {
      WordTopic.everydayConversation => Icons.chat_bubble_outline,
      WordTopic.workplace => Icons.work_outline,
      WordTopic.travel => Icons.flight_takeoff,
      WordTopic.social => Icons.people_outline,
      WordTopic.clarity => Icons.auto_awesome_outlined,
      WordTopic.academic => Icons.school_outlined,
    };
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openWord(BuildContext context, WordItem word) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(word: word, controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final word = controller.todayWord;
        final quickReview = controller.repository.words
            .where((w) => w.id != word.id)
            .take(3)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Wordiva'),
            actions: <Widget>[
              IconButton(
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: <Widget>[
                  Text(
                    _greeting(),
                    style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Build confidence with one clear word a day.',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  DailyWordCard(
                    word: word,
                    isSaved: controller.isSaved(word.id),
                    isLearned: controller.isLearned(word.id),
                    onTap: () => _openWord(context, word),
                    onToggleSaved: () => controller.toggleSaved(word.id),
                    onToggleLearned: () => controller.toggleLearned(word.id),
                  ),
                  const SizedBox(height: 16),
                  ProgressSummaryCard(
                    learnedCount: controller.learnedTodayCount,
                    dailyGoal: controller.dailyGoal,
                    streakDays: controller.streakDays,
                    totalLearned: controller.progress.learnedWordIds.length,
                    savedCount: controller.progress.savedWordIds.length,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Practice by topic',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => QuizSessionScreen(
                                topic: word.topic,
                                controller: controller,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Quick quiz'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 560 ? 3 : 2;
                      const spacing = 10.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (columns - 1)) / columns;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: WordTopic.values.map((topic) {
                          final count = controller.repository.wordsForTopic(topic).length;
                          return SizedBox(
                            width: itemWidth,
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => onSelectTopic(topic),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Icon(
                                        _iconForTopic(topic),
                                        color: scheme.primary,
                                        size: 22,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        topic.label,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelLarge?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$count words',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'More everyday words',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...quickReview.map(
                    (item) => WordListTile(
                      word: item,
                      isSaved: controller.isSaved(item.id),
                      isLearned: controller.isLearned(item.id),
                      onTap: () => _openWord(context, item),
                      onToggleSaved: () => controller.toggleSaved(item.id),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
