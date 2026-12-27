import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/quiz_question.dart';
import 'package:wordiva/screens/practice/quiz_session_screen.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

/// Hub for interactive drills: Context Cloze, Nuance Match, Tone Upgrade, and Daily Sprint.
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({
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
        final saved = controller.bookmarkedWords;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text('Practice Arena', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Test active recall in context and sharpen tone instincts under pressure.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: scheme.surfaceContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _MiniMetric(
                      icon: Icons.emoji_events_rounded,
                      color: palette.warning,
                      label: 'Quizzes Done',
                      value: '${controller.quizzesCompleted}',
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: scheme.outlineVariant,
                    ),
                    _MiniMetric(
                      icon: Icons.verified_rounded,
                      color: palette.success,
                      label: 'Best Accuracy',
                      value: controller.quizzesCompleted == 0
                          ? '--'
                          : '${controller.bestQuizPercent}%',
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: scheme.outlineVariant,
                    ),
                    _MiniMetric(
                      icon: Icons.stars_rounded,
                      color: scheme.primary,
                      label: 'Total XP',
                      value: '${controller.xp}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    WordivaTheme.brandPrimary,
                    WordivaTheme.brandSecondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stacked = constraints.maxWidth < 520;
                  final content = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 18,
                            color: WordivaTheme.brandAccent,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'FEATURED · 8 QUESTIONS',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        QuizMode.challenge8.title,
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        QuizMode.challenge8.subtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  );
                  final start = FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: WordivaTheme.brandPrimary,
                    ),
                    onPressed: () =>
                        _launchQuiz(context, QuizMode.challenge8),
                    child: const Text('Start'),
                  );
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        content,
                        const SizedBox(height: 14),
                        Align(alignment: Alignment.centerLeft, child: start),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: content),
                      const SizedBox(width: 12),
                      start,
                    ],
                  );
                },
              ),
            ),
            Text('Choose a Drill', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                final modes = QuizMode.values;
                if (!isWide) {
                  return Column(
                    children: [
                      for (var i = 0; i < modes.length; i++) ...[
                        _QuizModeCard(
                          mode: modes[i],
                          onStart: () => _launchQuiz(context, modes[i]),
                        ),
                        if (i < modes.length - 1) const SizedBox(height: 12),
                      ],
                    ],
                  );
                }

                final rows = <Widget>[];
                for (var i = 0; i < modes.length; i += 2) {
                  rows.add(
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _QuizModeCard(
                              mode: modes[i],
                              onStart: () => _launchQuiz(context, modes[i]),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: i + 1 < modes.length
                                ? _QuizModeCard(
                                    mode: modes[i + 1],
                                    onStart: () =>
                                        _launchQuiz(context, modes[i + 1]),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(children: rows);
              },
            ),
            if (saved.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Quick Recall · Saved Words', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: saved
                    .map(
                      (entry) => ActionChip(
                        avatar: CefrBadge(level: entry.cefr),
                        label: Text(entry.word),
                        onPressed: () => showWordDetailSheet(
                          context: context,
                          controller: controller,
                          entry: entry,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        );
      },
    );
  }

  void _launchQuiz(BuildContext context, QuizMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizSessionScreen(
          controller: controller,
          mode: mode,
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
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
      ),
    );
  }
}

class _QuizModeCard extends StatelessWidget {
  const _QuizModeCard({
    required this.mode,
    required this.onStart,
  });

  final QuizMode mode;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.wordivaPalette;

    final (IconData icon, Color bg, Color fg) = switch (mode) {
      QuizMode.challenge8 => (
          Icons.emoji_events_rounded,
          palette.streakContainer,
          palette.onStreakContainer,
        ),
      QuizMode.dailyMix => (
          Icons.bolt_rounded,
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      QuizMode.contextCloze => (
          Icons.edit_note_rounded,
          palette.successContainer,
          palette.onSuccessContainer,
        ),
      QuizMode.nuanceMatch => (
          Icons.psychology_alt_rounded,
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      QuizMode.toneUpgrade => (
          Icons.auto_fix_high_rounded,
          palette.warningContainer,
          palette.onWarningContainer,
        ),
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onStart,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: fg),
                  ),
                  const Spacer(),
                  Chip(
                    label: Text('${mode.defaultQuestionCount} Qs'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                mode.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mode.subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('Start'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
