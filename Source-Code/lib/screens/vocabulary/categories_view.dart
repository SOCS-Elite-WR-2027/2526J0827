import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/screens/vocabulary/flashcards_view.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/mastery_pill.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

IconData categoryIcon(WordCategory category) {
  return switch (category) {
    WordCategory.workplace => Icons.business_center_rounded,
    WordCategory.everyday => Icons.wb_sunny_rounded,
    WordCategory.persuasion => Icons.campaign_rounded,
    WordCategory.idioms => Icons.auto_awesome_rounded,
    WordCategory.academic => Icons.school_rounded,
  };
}

/// Responsive grid of topical vocabulary learning categories with progress.
class CategoriesView extends StatelessWidget {
  const CategoriesView({
    super.key,
    required this.controller,
    required this.onOpenCategory,
  });

  final WordivaController controller;
  final ValueChanged<WordCategory> onOpenCategory;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text('Learning Categories', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Pick a context to study words in the situations where they matter.',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1020
                    ? 3
                    : constraints.maxWidth >= 620
                    ? 2
                    : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: columns == 1 ? 1.85 : 1.35,
                  ),
                  itemCount: WordCategory.values.length,
                  itemBuilder: (context, index) {
                    final category = WordCategory.values[index];
                    return _CategoryCard(
                      category: category,
                      controller: controller,
                      onTap: () => onOpenCategory(category),
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.controller,
    required this.onTap,
  });

  final WordCategory category;
  final WordivaController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final total = controller.categoryWordCount(category);
    final mastered = controller.categoryMasteredCount(category);
    final progress = controller.categoryCompletion(category);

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
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      categoryIcon(category),
                      size: 22,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$mastered/$total',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  category.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '$total word${total == 1 ? '' : 's'} · ${(progress * 100).round()}% complete',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: scheme.primary,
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

/// Focused study screen for a single vocabulary category.
class CategoryStudyScreen extends StatelessWidget {
  const CategoryStudyScreen({
    super.key,
    required this.controller,
    required this.category,
  });

  final WordivaController controller;
  final WordCategory category;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final words = controller.wordsInCategory(category);
        final total = words.length;
        final mastered = controller.categoryMasteredCount(category);
        final progress = controller.categoryCompletion(category);

        return Scaffold(
          appBar: AppBar(title: Text(category.label)),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Card(
                    color: scheme.primaryContainer.withValues(alpha: 0.55),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                categoryIcon(category),
                                color: scheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  category.description,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$mastered of $total words mastered · ${(progress * 100).round()}%',
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => Scaffold(
                                    appBar: AppBar(
                                      title: Text('${category.label} Cards'),
                                    ),
                                    body: SafeArea(
                                      child: FlashcardsView(
                                        controller: controller,
                                        category: category,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.style_rounded, size: 18),
                            label: const Text('Practice this category'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Words in ${category.label}',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final twoCols = constraints.maxWidth >= 740;
                      if (!twoCols) {
                        return Column(
                          children: [
                            for (var i = 0; i < words.length; i++) ...[
                              _CategoryWordTile(
                                controller: controller,
                                entry: words[i],
                              ),
                              if (i < words.length - 1)
                                const SizedBox(height: 10),
                            ],
                          ],
                        );
                      }
                      final rows = <Widget>[];
                      for (var i = 0; i < words.length; i += 2) {
                        final second = i + 1 < words.length
                            ? words[i + 1]
                            : null;
                        rows.add(
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _CategoryWordTile(
                                    controller: controller,
                                    entry: words[i],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: second != null
                                      ? _CategoryWordTile(
                                          controller: controller,
                                          entry: second,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryWordTile extends StatelessWidget {
  const _CategoryWordTile({required this.controller, required this.entry});

  final WordivaController controller;
  final WordEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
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
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  CefrBadge(level: entry.cefr),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${entry.phonetic} · ${entry.partOfSpeech}',
                style: textTheme.bodySmall?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                entry.plainEnglish,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              MasteryPill(status: controller.masteryOf(entry.id)),
            ],
          ),
        ),
      ),
    );
  }
}
