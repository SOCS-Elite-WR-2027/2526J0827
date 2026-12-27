import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/data/quiz_generator.dart';
import 'package:wordiva/models/quiz_question.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/stat_ring.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

/// Interactive quiz runner with instant coaching feedback and XP summary.
class QuizSessionScreen extends StatefulWidget {
  const QuizSessionScreen({
    super.key,
    required this.controller,
    required this.mode,
    this.seed,
  });

  final WordivaController controller;
  final QuizMode mode;
  final int? seed;

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  late List<QuizQuestion> _questions;
  final List<int?> _answers = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  bool _finished = false;
  bool _resultRecorded = false;

  int? get _selectedOptionIndex =>
      _answers.isEmpty ? null : _answers[_currentIndex];

  @override
  void initState() {
    super.initState();
    _loadQuestions(seed: widget.seed);
  }

  void _loadQuestions({int? seed}) {
    _questions = QuizGenerator.generate(widget.mode, seed: seed);
    _answers
      ..clear()
      ..addAll(List<int?>.filled(_questions.length, null));
    _currentIndex = 0;
    _correctCount = 0;
    _finished = false;
    _resultRecorded = false;
  }

  void _selectAnswer(int index) {
    if (_selectedOptionIndex != null) return;
    final question = _questions[_currentIndex];
    setState(() {
      _answers[_currentIndex] = index;
      if (index == question.correctIndex) {
        _correctCount++;
      }
    });
  }

  Future<void> _advance() async {
    if (_selectedOptionIndex == null) return;
    if (_currentIndex + 1 >= _questions.length) {
      if (!_resultRecorded) {
        _resultRecorded = true;
        await widget.controller.recordQuizResult(
          correctCount: _correctCount,
          totalCount: _questions.length,
        );
      }
      if (!mounted) return;
      setState(() => _finished = true);
    } else {
      setState(() => _currentIndex++);
    }
  }

  void _goPrevious() {
    if (_currentIndex == 0) return;
    setState(() => _currentIndex--);
  }

  void _restart() {
    setState(() => _loadQuestions());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.wordivaPalette;

    if (_finished) {
      final total = _questions.isEmpty ? 1 : _questions.length;
      final accuracy = ((_correctCount / total) * 100).round();
      final xpEarned = (_correctCount * 15) + 10;

      return Scaffold(
        appBar: AppBar(title: Text(widget.mode.title)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      children: [
                        StatRing(
                          progress: _correctCount / total,
                          centerText: '$accuracy%',
                          subLabel: 'accuracy',
                          size: 108,
                          strokeWidth: 10,
                          color: accuracy >= 70
                              ? palette.success
                              : scheme.primary,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          accuracy >= 80
                              ? 'Sharp Expression!'
                              : accuracy >= 50
                              ? 'Solid Progress!'
                              : 'Warm-Up Complete!',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Final score: $_correctCount / ${_questions.length}',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You answered $_correctCount out of ${_questions.length} correctly.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$accuracy% accuracy ? +$xpEarned XP earned',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 22),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final stacked = constraints.maxWidth < 420;
                            final newRound = OutlinedButton.icon(
                              onPressed: _restart,
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('New Round'),
                            );
                            final done = FilledButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Done'),
                            );
                            if (stacked) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  newRound,
                                  const SizedBox(height: 12),
                                  done,
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: newRound),
                                const SizedBox(width: 12),
                                Expanded(child: done),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Review answers',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < _questions.length; i++) ...[
                          _ReviewRow(
                            number: i + 1,
                            question: _questions[i],
                            chosen: _answers[i],
                            successColor: palette.success,
                            errorColor: scheme.error,
                          ),
                          if (i < _questions.length - 1)
                            const Divider(height: 18),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final answered = _selectedOptionIndex != null;
    final relatedEntry = question.relatedWordId == null
        ? null
        : widget.controller.findWordById(question.relatedWordId!);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              label: Text('$_correctCount correct'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            key: ValueKey(_currentIndex),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            children: [
              Row(
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      question.mode.title,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < _questions.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == _questions.length - 1 ? 0 : 5,
                        ),
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: _answers[i] == null
                                ? (i == _currentIndex
                                      ? scheme.primary
                                      : scheme.surfaceContainerHighest)
                                : (_answers[i] == _questions[i].correctIndex
                                      ? palette.success
                                      : scheme.error),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                question.prompt,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  question.contextQuote,
                  style: textTheme.bodyLarge?.copyWith(
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(question.options.length, (i) {
                final optionText = question.options[i];
                final isCorrect = i == question.correctIndex;
                final isChosen = _selectedOptionIndex == i;
                final letter = String.fromCharCode(65 + i);

                Color? cardColor;
                Color borderColor = scheme.outlineVariant;
                IconData? statusIcon;
                Color? statusColor;

                if (answered) {
                  if (isCorrect) {
                    cardColor = palette.successContainer.withValues(
                      alpha: 0.65,
                    );
                    borderColor = palette.success;
                    statusIcon = Icons.check_circle_rounded;
                    statusColor = palette.success;
                  } else if (isChosen) {
                    cardColor = scheme.errorContainer.withValues(alpha: 0.65);
                    borderColor = scheme.error;
                    statusIcon = Icons.cancel_rounded;
                    statusColor = scheme.error;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: borderColor,
                        width: answered && (isCorrect || isChosen) ? 1.8 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: answered ? null : () => _selectAnswer(i),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: scheme.surfaceContainerHighest,
                              child: Text(
                                letter,
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                optionText,
                                style: textTheme.bodyLarge,
                              ),
                            ),
                            if (statusIcon != null) ...[
                              const SizedBox(width: 8),
                              Icon(statusIcon, color: statusColor),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (answered) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 18,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _selectedOptionIndex == question.correctIndex
                                ? 'Great instinct!'
                                : 'Coach Note',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        question.explanation,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                      if (relatedEntry != null) ...[
                        const SizedBox(height: 10),
                        ActionChip(
                          avatar: const Icon(Icons.menu_book_rounded, size: 16),
                          label: Text('Inspect "${relatedEntry.word}"'),
                          onPressed: () => showWordDetailSheet(
                            context: context,
                            controller: widget.controller,
                            entry: relatedEntry,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 420;
                    final previous = OutlinedButton.icon(
                      onPressed: _currentIndex == 0 ? null : _goPrevious,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Previous'),
                    );
                    final next = FilledButton.icon(
                      onPressed: _selectedOptionIndex == null ? null : _advance,
                      icon: Icon(
                        _currentIndex + 1 >= _questions.length
                            ? Icons.done_all_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _currentIndex + 1 >= _questions.length
                            ? 'See Results'
                            : 'Next Question',
                      ),
                    );
                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          previous,
                          const SizedBox(height: 12),
                          next,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: previous),
                        const SizedBox(width: 12),
                        Expanded(child: next),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.number,
    required this.question,
    required this.chosen,
    required this.successColor,
    required this.errorColor,
  });

  final int number;
  final QuizQuestion question;
  final int? chosen;
  final Color successColor;
  final Color errorColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final correct = chosen == question.correctIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 18,
              color: correct ? successColor : errorColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Q$number · ${question.prompt}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (!correct && chosen != null)
          Padding(
            padding: const EdgeInsets.only(left: 26, bottom: 2),
            child: Text(
              'Your answer: ${question.options[chosen!]}',
              style: textTheme.bodySmall?.copyWith(color: errorColor),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: Text(
            'Correct: ${question.options[question.correctIndex]}',
            style: textTheme.bodySmall?.copyWith(color: successColor),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 26, top: 4),
          child: Text(
            question.explanation,
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
