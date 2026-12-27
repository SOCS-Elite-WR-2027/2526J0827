import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/communication_scenario.dart';
import 'package:wordiva/models/quiz_question.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/screens/practice/quiz_session_screen.dart';
import 'package:wordiva/screens/speak/scenario_detail_screen.dart';
import 'package:wordiva/services/pronunciation_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/mastery_pill.dart';
import 'package:wordiva/widgets/stat_ring.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

/// Daily dashboard highlighting Word of the Day, goal progress, streak,
/// and direct entry points into flashcards, scenarios, and quizzes.
class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onStartFlashcards,
    required this.onBrowseWords,
    required this.onOpenSpeakTab,
    required this.onOpenDailyWord,
  });

  final WordivaController controller;
  final VoidCallback onStartFlashcards;
  final VoidCallback onBrowseWords;
  final VoidCallback onOpenSpeakTab;
  final VoidCallback onOpenDailyWord;

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final palette = context.wordivaPalette;

        final wordOfDay = controller.wordOfTheDay;
        final featuredScenario = controller.featuredScenario;
        final recentWords = controller.recentWords;

        final heroHeader = _HeaderBanner(
          greeting: _greeting(DateTime.now()),
          levelNumber: controller.levelNumber,
          levelTitle: controller.levelTitle,
          streakDays: controller.streakDays,
          xp: controller.xp,
        );
        final dailyGoalCard = _DailyGoalCard(
          reviewedToday: controller.todayWordsReviewed,
          dailyGoal: controller.dailyGoalWords,
          goalProgress: controller.dailyGoalProgress,
          xpIntoLevel: controller.xpIntoCurrentLevel,
          masteredCount: controller.masteredCount,
          totalWords: controller.allWords.length,
        );
        final wordOfDayCard = _WordOfTheDayCard(
          entry: wordOfDay,
          isBookmarked: controller.isBookmarked(wordOfDay.id),
          mastery: controller.masteryOf(wordOfDay.id),
          onToggleBookmark: () => controller.toggleBookmark(wordOfDay.id),
          onOpenDetails: () => showWordDetailSheet(
            context: context,
            controller: controller,
            entry: wordOfDay,
          ),
          onOpenDailyWord: onOpenDailyWord,
          onListen: () async {
            final spoken = await const PronunciationService().speak(
              wordOfDay.word,
            );
            if (!spoken && context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      '${wordOfDay.syllableText} · ${wordOfDay.phonetic}',
                    ),
                  ),
                );
            }
          },
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 880) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heroHeader,
                      const SizedBox(height: 18),
                      dailyGoalCard,
                      const SizedBox(height: 20),
                      wordOfDayCard,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          heroHeader,
                          const SizedBox(height: 18),
                          dailyGoalCard,
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(child: wordOfDayCard),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text('Today’s Practice Path', style: textTheme.titleLarge),
                const Spacer(),
                TextButton(
                  onPressed: onBrowseWords,
                  child: const Text('Explore lexicon'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                final cards = [
                  _QuickActionCard(
                    icon: Icons.style_rounded,
                    accent: scheme.primary,
                    accentContainer: scheme.primaryContainer,
                    onAccentContainer: scheme.onPrimaryContainer,
                    badge: '${controller.dueFlashcardCount} due',
                    title: 'Flashcard Review',
                    subtitle: 'Active recall with spaced confidence grading',
                    onTap: onStartFlashcards,
                  ),
                  _QuickActionCard(
                    icon: Icons.forum_rounded,
                    accent: scheme.tertiary,
                    accentContainer: scheme.tertiaryContainer,
                    onAccentContainer: scheme.onTertiaryContainer,
                    badge: '${featuredScenario.estimatedMinutes} min studio',
                    title: featuredScenario.title,
                    subtitle: featuredScenario.subtitle,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ScenarioDetailScreen(
                            controller: controller,
                            scenario: featuredScenario,
                          ),
                        ),
                      );
                    },
                  ),
                  _QuickActionCard(
                    icon: Icons.bolt_rounded,
                    accent: palette.success,
                    accentContainer: palette.successContainer,
                    onAccentContainer: palette.onSuccessContainer,
                     badge: '8 questions',
                     title: '8-Question Challenge',
                     subtitle:
                         'Mix context cloze, precision match, and tone upgrades',
                     onTap: () {
                       Navigator.of(context).push(
                         MaterialPageRoute<void>(
                           builder: (_) => QuizSessionScreen(
                             controller: controller,
                             mode: QuizMode.challenge8,
                           ),
                         ),
                       );
                     },
                  ),
                ];

                if (!isWide) {
                  return Column(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        cards[i],
                        if (i < cards.length - 1) const SizedBox(height: 12),
                      ],
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      Expanded(child: cards[i]),
                      if (i < cards.length - 1) const SizedBox(width: 12),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            _CommunicationSpotlight(
              scenario: featuredScenario,
              onOpenSpeakTab: onOpenSpeakTab,
              onOpenScenario: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ScenarioDetailScreen(
                      controller: controller,
                      scenario: featuredScenario,
                    ),
                  ),
                );
              },
            ),
            if (recentWords.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('Recently Practiced', style: textTheme.titleLarge),
              const SizedBox(height: 10),
              SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recentWords.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final entry = recentWords[index];
                    return SizedBox(
                      width: 210,
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => showWordDetailSheet(
                            context: context,
                            controller: controller,
                            entry: entry,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.word,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    CefrBadge(level: entry.cefr),
                                  ],
                                ),
                                Text(
                                  entry.plainEnglish,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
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
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({
    required this.greeting,
    required this.levelNumber,
    required this.levelTitle,
    required this.streakDays,
    required this.xp,
  });

  final String greeting;
  final int levelNumber;
  final String levelTitle;
  final int streakDays;
  final int xp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.wordivaPalette;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Lv. $levelNumber · $levelTitle',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: palette.streakContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 18,
                    color: palette.streak,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$streakDays d',
                    style: textTheme.labelLarge?.copyWith(
                      color: palette.onStreakContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.stars_rounded,
                    size: 18,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$xp XP',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({
    required this.reviewedToday,
    required this.dailyGoal,
    required this.goalProgress,
    required this.xpIntoLevel,
    required this.masteredCount,
    required this.totalWords,
  });

  final int reviewedToday;
  final int dailyGoal;
  final double goalProgress;
  final int xpIntoLevel;
  final int masteredCount;
  final int totalWords;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.wordivaPalette;
    final textTheme = Theme.of(context).textTheme;
    final goalReached = reviewedToday >= dailyGoal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            StatRing(
              progress: goalProgress,
              centerText: '$reviewedToday/$dailyGoal',
              subLabel: 'today',
              color: goalReached ? palette.success : scheme.primary,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goalReached
                        ? 'Daily goal complete!'
                        : 'Daily vocabulary rhythm',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    goalReached
                        ? 'Great momentum. Keep sharpening tone or try a quiz.'
                        : 'Review ${dailyGoal - reviewedToday} more word${dailyGoal - reviewedToday == 1 ? '' : 's'} to hit today’s target.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: xpIntoLevel / 150,
                      minHeight: 7,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$masteredCount of $totalWords words mastered · ${150 - xpIntoLevel} XP to next level',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WordOfTheDayCard extends StatelessWidget {
  const _WordOfTheDayCard({
    required this.entry,
    required this.isBookmarked,
    required this.mastery,
    required this.onToggleBookmark,
    required this.onOpenDetails,
    required this.onOpenDailyWord,
    required this.onListen,
  });

  final WordEntry entry;
  final bool isBookmarked;
  final MasteryStatus mastery;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpenDetails;
  final VoidCallback onOpenDailyWord;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            scheme.secondaryContainer.withValues(alpha: 0.78),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onOpenDetails,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wb_sunny_rounded,
                          size: 14,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'WORD OF THE DAY',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CefrBadge(level: entry.cefr),
                  const Spacer(),
                  IconButton(
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Save word',
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.word,
                          style: textTheme.headlineLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              entry.phonetic,
                              style: textTheme.titleSmall?.copyWith(
                                color: scheme.onPrimaryContainer.withValues(
                                  alpha: 0.85,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '· ${entry.partOfSpeech}',
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onPrimaryContainer.withValues(
                                  alpha: 0.8,
                                ),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Pronounce word',
                    onPressed: onListen,
                    icon: const Icon(Icons.volume_up_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.plainEnglish,
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Upgrade: “${entry.upgradeTo}”',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.88),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  MasteryPill(status: mastery),
                  const Spacer(),
                  IconButton.filledTonal(
                    tooltip: 'Daily word archive',
                    onPressed: onOpenDailyWord,
                    icon: const Icon(Icons.calendar_month_rounded, size: 20),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: onOpenDetails,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Deep Dive'),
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.accent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final Color accentContainer;
  final Color onAccentContainer;
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: onAccentContainer, size: 22),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommunicationSpotlight extends StatelessWidget {
  const _CommunicationSpotlight({
    required this.scenario,
    required this.onOpenSpeakTab,
    required this.onOpenScenario,
  });

  final CommunicationScenario scenario;
  final VoidCallback onOpenSpeakTab;
  final VoidCallback onOpenScenario;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.record_voice_over_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Communication Coach Tip',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenSpeakTab,
                  child: const Text('All studios'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              scenario.coachPrinciple,
              style: textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CefrBadge(level: scenario.cefr),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Featured: ${scenario.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                FilledButton.tonal(
                  onPressed: onOpenScenario,
                  child: const Text('Practice'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
