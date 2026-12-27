import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/live_dictionary_card.dart';
import 'package:wordiva/widgets/mastery_pill.dart';
import 'package:wordiva/widgets/pronunciation_bar.dart';

/// Opens a rich Material 3 detail sheet for [entry] with examples,
/// speech upgrade comparisons, collocations, nuance notes, and mastery controls.
Future<void> showWordDetailSheet({
  required BuildContext context,
  required WordivaController controller,
  required WordEntry entry,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.86,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return _WordDetailSheetBody(
            controller: controller,
            entry: entry,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _WordDetailSheetBody extends StatelessWidget {
  const _WordDetailSheetBody({
    required this.controller,
    required this.entry,
    required this.scrollController,
  });

  final WordivaController controller;
  final WordEntry entry;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final palette = context.wordivaPalette;
        final mastery = controller.masteryOf(entry.id);
        final bookmarked = controller.isBookmarked(entry.id);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              CefrBadge(level: entry.cefr, showTitle: true),
                              Chip(
                                label: Text(entry.category.label),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                              MasteryPill(status: mastery),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            entry.word,
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            entry.partOfSpeech,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: bookmarked ? 'Remove bookmark' : 'Save word',
                      onPressed: () => controller.toggleBookmark(entry.id),
                      icon: Icon(
                        bookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: bookmarked ? scheme.primary : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PronunciationBar(entry: entry),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meaning',
                        style: textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(entry.definition, style: textTheme.bodyLarge),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: scheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'In plain English: ${entry.plainEnglish}',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LiveDictionaryCard(word: entry.word),
                const SizedBox(height: 16),
                _UpgradeSpeechCard(entry: entry),
                const SizedBox(height: 16),
                Text('Natural Collocations', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.collocations
                      .map(
                        (pair) => ActionChip(
                          avatar: const Icon(Icons.copy_rounded, size: 15),
                          label: Text(pair),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: pair));
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text('Copied "$pair"')),
                              );
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                Text('Real-World Examples', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                ...entry.examples.map(
                  (example) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    example.contextLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Copy sentence',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.content_copy_rounded,
                                    size: 16,
                                  ),
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: example.sentence),
                                    );
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text('Example copied'),
                                        ),
                                      );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '“${example.sentence}”',
                              style: textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.psychology_alt_rounded,
                        color: scheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nuance & Usage Note',
                              style: textTheme.labelLarge?.copyWith(
                                color: scheme.onTertiaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.nuanceTip,
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onTertiaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Related Shades of Meaning', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.synonyms
                      .map((syn) => Chip(label: Text(syn)))
                      .toList(),
                ),
                const SizedBox(height: 22),
                Text('Update Mastery Progress', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _markMastery(context, MasteryStatus.learning),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: mastery == MasteryStatus.learning
                              ? palette.warningContainer
                              : null,
                        ),
                        child: const Text('Learning'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () =>
                            _markMastery(context, MasteryStatus.familiar),
                        child: const Text('Familiar'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            _markMastery(context, MasteryStatus.mastered),
                        child: const Text('Mastered'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _markMastery(BuildContext context, MasteryStatus status) async {
    await controller.reviewWord(entry.id, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '"${entry.word}" marked as ${status.label} · +${status.xpValue} XP',
          ),
        ),
      );
  }
}

class _UpgradeSpeechCard extends StatelessWidget {
  const _UpgradeSpeechCard({required this.entry});

  final WordEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.wordivaPalette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_fix_high_rounded,
                size: 18,
                color: scheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Upgrade Your Speech',
                style: textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Instead of:',
            style: textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '“${entry.upgradeFrom}”',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.successContainer.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Try saying:',
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.onSuccessContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '“${entry.upgradeTo}”',
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.onSuccessContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
