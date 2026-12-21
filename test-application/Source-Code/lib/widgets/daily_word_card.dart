import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';

/// Highlighted hero card displaying the Word of the Day on TodayScreen.
class DailyWordCard extends StatelessWidget {
  const DailyWordCard({
    super.key,
    required this.word,
    this.isSaved = false,
    this.isLearned = false,
    this.onTap,
    this.onToggleSaved,
    this.onToggleLearned,
  });

  final WordItem word;
  final bool isSaved;
  final bool isLearned;
  final VoidCallback? onTap;
  final VoidCallback? onToggleSaved;
  final VoidCallback? onToggleLearned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final firstExample = word.examples.isNotEmpty ? word.examples.first : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'WORD OF THE DAY',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (onToggleSaved != null)
                    IconButton(
                      onPressed: onToggleSaved,
                      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                      tooltip: isSaved ? 'Remove bookmark' : 'Save word',
                      color: scheme.onPrimaryContainer,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                word.word,
                style: textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${word.phonetic}  ·  ${word.partOfSpeech}  ·  ${word.difficulty.label}',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                word.simpleMeaning,
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  height: 1.35,
                ),
              ),
              if (firstExample != null) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        firstExample.context.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '"${firstExample.sentence}"',
                        style: textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  if (onTap != null)
                    FilledButton.icon(
                      onPressed: onTap,
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Study word'),
                    ),
                  if (onToggleLearned != null)
                    OutlinedButton.icon(
                      onPressed: onToggleLearned,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.onPrimaryContainer,
                        side: BorderSide(
                          color: scheme.onPrimaryContainer.withValues(alpha: 0.35),
                        ),
                      ),
                      icon: Icon(
                        isLearned ? Icons.check_circle : Icons.check_circle_outline,
                        size: 18,
                      ),
                      label: Text(isLearned ? 'Learned' : 'Mark learned'),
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
