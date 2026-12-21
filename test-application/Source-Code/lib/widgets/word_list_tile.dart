import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';

/// Compact card row summarizing a WordItem for Explore and Saved lists.
class WordListTile extends StatelessWidget {
  const WordListTile({
    super.key,
    required this.word,
    this.isSaved = false,
    this.isLearned = false,
    this.onTap,
    this.onToggleSaved,
  });

  final WordItem word;
  final bool isSaved;
  final bool isLearned;
  final VoidCallback? onTap;
  final VoidCallback? onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        onTap: onTap,
        title: Row(
          children: <Widget>[
            Flexible(
              child: Text(
                word.word,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (isLearned) ...<Widget>[
              const SizedBox(width: 6),
              Icon(Icons.check_circle, size: 16, color: scheme.primary),
            ],
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                word.simpleMeaning,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                '${word.topic.label} · ${word.difficulty.label}',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (onToggleSaved != null)
              IconButton(
                onPressed: onToggleSaved,
                tooltip: isSaved ? 'Remove bookmark' : 'Save word',
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
