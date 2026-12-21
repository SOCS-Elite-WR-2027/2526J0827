import 'package:material_ui/material_ui.dart';

import '../models/practice_question.dart';
import '../models/word_item.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state_view.dart';

/// Interactive question-by-question quiz session with instant explanations.
class QuizSessionScreen extends StatefulWidget {
  const QuizSessionScreen({
    super.key,
    required this.topic,
    required this.controller,
  });

  final WordTopic topic;
  final AppController controller;

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  late final List<PracticeQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.controller.repository.questionsForTopic(widget.topic);
  }

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    final current = _questions[_currentIndex];
    setState(() {
      _selectedOption = index;
      if (index == current.correctIndex) {
        _score += 1;
      }
    });
  }

  Future<void> _next() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
      });
      return;
    }
    await widget.controller.recordQuizAttempt(
      topic: widget.topic,
      score: _score,
      total: _questions.length,
    );
    if (mounted) {
      setState(() => _completed = true);
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _completed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.topic.label)),
        body: const EmptyStateView(
          icon: Icons.quiz_outlined,
          title: 'No questions available',
          message: 'This topic does not have practice questions yet.',
        ),
      );
    }

    if (_completed) {
      final percent = ((_score / _questions.length) * 100).round();
      final praise = percent >= 80
          ? 'Excellent recall!'
          : percent >= 50
              ? 'Solid progress!'
              : 'Good warm-up — review the words and try again.';

      return Scaffold(
        appBar: AppBar(title: Text('${widget.topic.label} Summary')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        percent >= 80 ? Icons.emoji_events : Icons.thumb_up_outlined,
                        size: 56,
                        color: scheme.secondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '$_score / ${_questions.length}',
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$percent% correct · $praise',
                        style: textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _restart,
                              child: const Text('Try again'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Done'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final answered = _selectedOption != null;
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic.label),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const Spacer(),
                  Text(
                    'Score: $_score',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        question.type == QuestionType.contextBlank
                            ? 'FILL IN THE BLANK'
                            : 'MEANING CHECK',
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        question.prompt,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...List<Widget>.generate(question.options.length, (index) {
                final option = question.options[index];
                final isSelected = _selectedOption == index;
                final isCorrect = index == question.correctIndex;

                Color? borderColor;
                Color? backgroundColor;
                IconData? trailingIcon;

                if (answered) {
                  if (isCorrect) {
                    borderColor = Colors.green;
                    backgroundColor = Colors.green.withValues(alpha: 0.12);
                    trailingIcon = Icons.check_circle;
                  } else if (isSelected) {
                    borderColor = scheme.error;
                    backgroundColor = scheme.errorContainer.withValues(alpha: 0.45);
                    trailingIcon = Icons.cancel;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: backgroundColor ?? scheme.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: borderColor ?? scheme.outlineVariant,
                        width: (isSelected || (answered && isCorrect)) ? 1.8 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: answered ? null : () => _selectOption(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(option, style: textTheme.bodyLarge),
                            ),
                            if (trailingIcon != null)
                              Icon(
                                trailingIcon,
                                color: isCorrect ? Colors.green : scheme.error,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (answered) ...<Widget>[
                const SizedBox(height: 10),
                Card(
                  color: _selectedOption == question.correctIndex
                      ? Colors.green.withValues(alpha: 0.1)
                      : scheme.errorContainer.withValues(alpha: 0.35),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _selectedOption == question.correctIndex ? 'Correct!' : 'Not quite',
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(question.explanation, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _next,
                  icon: Icon(
                    _currentIndex + 1 < _questions.length ? Icons.arrow_forward : Icons.check,
                  ),
                  label: Text(
                    _currentIndex + 1 < _questions.length ? 'Next question' : 'See results',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
