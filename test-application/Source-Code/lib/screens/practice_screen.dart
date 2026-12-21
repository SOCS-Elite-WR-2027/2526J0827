import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';
import '../state/app_controller.dart';
import 'quiz_session_screen.dart';

/// Topic-based practice hub displaying per-topic quiz stats and launch buttons.
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.controller});

  final AppController controller;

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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final attempts = controller.progress.quizAttempts;
        final totalAnswered = attempts.fold<int>(0, (sum, a) => sum + a.total);
        final totalCorrect = attempts.fold<int>(0, (sum, a) => sum + a.score);
        final overallAccuracy =
            totalAnswered == 0 ? 0 : ((totalCorrect / totalAnswered) * 100).round();

        return Scaffold(
          appBar: AppBar(title: const Text('Practice')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: <Widget>[
                  Card(
                    color: scheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Check your understanding',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  attempts.isEmpty
                                      ? 'Pick any topic below to start a quick offline quiz.'
                                      : '${attempts.length} quizzes completed · $overallAccuracy% accuracy',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSecondaryContainer.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: scheme.secondary.withValues(alpha: 0.2),
                            child: Icon(Icons.emoji_events_outlined, color: scheme.secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Choose a topic',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...WordTopic.values.map((topic) {
                    final qCount = controller.repository.questionsForTopic(topic).length;
                    final best = controller.bestScoreForTopic(topic);
                    final plays = controller.attemptCountForTopic(topic);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(_iconForTopic(topic), color: scheme.primary),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        topic.label,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$qCount questions · ${plays == 0 ? 'Not tried yet' : 'Best ${(best! * 100).round()}%'}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                FilledButton.tonal(
                                  onPressed: qCount == 0
                                      ? null
                                      : () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => QuizSessionScreen(
                                                topic: topic,
                                                controller: controller,
                                              ),
                                            ),
                                          );
                                        },
                                  child: Text(plays == 0 ? 'Start' : 'Retry'),
                                ),
                              ],
                            ),
                            if (best != null) ...<Widget>[
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: best,
                                  minHeight: 6,
                                  backgroundColor: scheme.surfaceContainerHighest,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
