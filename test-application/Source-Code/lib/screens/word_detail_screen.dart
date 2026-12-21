import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';
import '../state/app_controller.dart';
import 'quiz_session_screen.dart';

/// Detailed explanation, everyday tip, real-life examples, and topic quiz shortcut.
class WordDetailScreen extends StatelessWidget {
  const WordDetailScreen({
    super.key,
    required this.word,
    required this.controller,
  });

  final WordItem word;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final saved = controller.isSaved(word.id);
        final learned = controller.isLearned(word.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(word.word),
            actions: <Widget>[
              IconButton(
                onPressed: () => controller.toggleSaved(word.id),
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                tooltip: saved ? 'Remove bookmark' : 'Save word',
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: <Widget>[
                  Card(
                    color: scheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              Chip(
                                label: Text(word.topic.label),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(word.difficulty.label),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            word.word,
                            style: textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${word.phonetic}  ·  ${word.partOfSpeech}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            word.simpleMeaning,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(Icons.lightbulb_outline, color: scheme.secondary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Everyday tip',
                                  style: textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.secondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  word.everydayTip,
                                  style: textTheme.bodyMedium?.copyWith(height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Everyday examples',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...word.examples.map(
                    (example) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              example.context.toUpperCase(),
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '"${example.sentence}"',
                              style: textTheme.bodyLarge?.copyWith(
                                fontStyle: FontStyle.italic,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              example.note,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (word.synonyms.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    Text(
                      'Similar words',
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: word.synonyms
                          .map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact))
                          .toList(),
                    ),
                  ],
                  if (word.antonyms.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    Text(
                      'Opposites',
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: word.antonyms
                          .map((a) => Chip(label: Text(a), visualDensity: VisualDensity.compact))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => controller.toggleLearned(word.id),
                          icon: Icon(
                            learned ? Icons.check_circle : Icons.check_circle_outline,
                          ),
                          label: Text(learned ? 'Learned' : 'Mark learned'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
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
                          icon: const Icon(Icons.quiz_outlined),
                          label: const Text('Practice topic'),
                        ),
                      ),
                    ],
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
