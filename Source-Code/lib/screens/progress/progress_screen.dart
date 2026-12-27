import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/stat_ring.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

/// Mastery analytics, saved vocabulary, daily goal settings, and Material 3 theme mode.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.controller,
  });

  final WordivaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final palette = context.wordivaPalette;

        final totalWords = controller.allWords.length;
        final mastered = controller.masteredCount;
        final inProgress = controller.inProgressCount;
        final unseen = controller.unseenCount;
        final masteredRatio = totalWords == 0 ? 0.0 : mastered / totalWords;
        final savedWords = controller.bookmarkedWords;
        final scenariosDone = controller.allScenarios
            .where((s) => controller.isScenarioCompleted(s.id))
            .length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text('Your Progress', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Track vocabulary mastery, communication studios, and daily habits.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    StatRing(
                      progress: masteredRatio,
                      centerText: '${(masteredRatio * 100).round()}%',
                      subLabel: 'mastered',
                      size: 90,
                      strokeWidth: 9,
                      color: palette.success,
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lv. ${controller.levelNumber} · ${controller.levelTitle}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: [
                              _CountStat(
                                label: 'Mastered',
                                value: '$mastered',
                                color: palette.success,
                              ),
                              _CountStat(
                                label: 'Learning',
                                value: '$inProgress',
                                color: palette.warning,
                              ),
                              _CountStat(
                                label: 'New',
                                value: '$unseen',
                                color: scheme.onSurfaceVariant,
                              ),
                              _CountStat(
                                label: 'Studios',
                                value:
                                    '$scenariosDone/${controller.allScenarios.length}',
                                color: scheme.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Skill Breakdown', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: WordCategory.values.map((category) {
                    final ratio = controller.categoryCompletion(category);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  category.label,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${(ratio * 100).round()}%',
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Saved Vocabulary (${savedWords.length})',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            if (savedWords.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'Bookmark words from Today or the Vocabulary tab to build a personal shortlist.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: savedWords
                      .map(
                        (entry) => ListTile(
                          title: Text(
                            entry.word,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            entry.plainEnglish,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          leading: CefrBadge(level: entry.cefr),
                          trailing: IconButton(
                            tooltip: 'Remove bookmark',
                            icon: const Icon(Icons.bookmark_remove_outlined),
                            onPressed: () =>
                                controller.toggleBookmark(entry.id),
                          ),
                          onTap: () => showWordDetailSheet(
                            context: context,
                            controller: controller,
                            entry: entry,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 20),
            Text('Preferences', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Appearance', style: textTheme.titleMedium),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 18),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 18),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 18),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {controller.themeMode},
                        onSelectionChanged: (selection) {
                          controller.setThemeMode(selection.first);
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Daily Word Goal', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [3, 5, 8, 10].map((goal) {
                        return ChoiceChip(
                          label: Text('$goal words/day'),
                          selected: controller.dailyGoalWords == goal,
                          onSelected: (_) => controller.setDailyGoal(goal),
                        );
                      }).toList(),
                    ),
                    const Divider(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reset Learning Progress',
                                style: textTheme.titleSmall?.copyWith(
                                  color: scheme.error,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Clears mastery scores, streaks, and scenario checkmarks.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () => _confirmReset(context),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Wordiva progress?'),
        content: const Text(
          'This will clear your mastery ratings, completed communication studios, and XP while keeping your theme setting.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await controller.resetProgress();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Learning progress reset')),
        );
    }
  }
}

class _CountStat extends StatelessWidget {
  const _CountStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
