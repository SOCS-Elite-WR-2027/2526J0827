import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:wordiva/data/learning_data.dart';
import 'package:wordiva/services/progress_storage.dart';

bool _isCorrectAnswer(String? selected, String answer) =>
    selected?.trim().toLowerCase() == answer.trim().toLowerCase();

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, this.topicNotifier});
  final ValueNotifier<String?>? topicNotifier;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

enum _QType { meaning, fillBlank, matching, synonym, antonym, sentence }

class _QuizQuestion {
  const _QuizQuestion({
    required this.type,
    required this.prompt,
    required this.options,
    required this.answer,
    this.hint,
  });
  final _QType type;
  final String prompt;
  final List<String> options;
  final String answer;
  final String? hint;
}

class _QuizScreenState extends State<QuizScreen> {
  final _progress = ProgressStorage();
  Random _rand = Random();
  List<_QuizQuestion> _questions = [];
  List<String?> _answers = [];
  int _index = 0;
  bool _finished = false;
  String _mode = 'Daily Challenge';
  String? _activeTopic;
  String? _saveError;

  String? get _currentAnswer =>
      _index >= 0 && _index < _answers.length ? _answers[_index] : null;

  int get _score => _answers.indexed
      .where(
        (item) =>
            item.$1 < _questions.length &&
            _isCorrectAnswer(item.$2, _questions[item.$1].answer),
      )
      .length;

  static const _synPairs = {
    'happy': 'joyful',
    'big': 'large',
    'fast': 'quick',
    'smart': 'clever',
    'hard': 'difficult',
    'easy': 'simple',
    'begin': 'start',
    'help': 'assist',
    'important': 'significant',
    'calm': 'peaceful',
  };
  static const _antPairs = {
    'hot': 'cold',
    'big': 'small',
    'fast': 'slow',
    'happy': 'sad',
    'easy': 'difficult',
    'strong': 'weak',
    'early': 'late',
    'full': 'empty',
    'light': 'dark',
    'success': 'failure',
  };

  @override
  void initState() {
    super.initState();
    _activeTopic = widget.topicNotifier?.value;
    widget.topicNotifier?.addListener(_handleTopic);
    _buildQuiz();
  }

  void _handleTopic() {
    final topic = widget.topicNotifier?.value;
    if (topic == null || topic.isEmpty) return;
    widget.topicNotifier?.value = null;
    setState(() => _activeTopic = topic);
    _buildQuiz(topic: topic);
  }

  @override
  void dispose() {
    widget.topicNotifier?.removeListener(_handleTopic);
    super.dispose();
  }

  void _buildQuiz({String? topic}) {
    final requestedTopic = topic ?? _activeTopic;
    final days = DateTime.now().difference(DateTime(2024)).inDays;
    _rand = _mode == 'Daily Challenge'
        ? Random(days)
        : Random(DateTime.now().microsecondsSinceEpoch);
    final source = requestedTopic == null
        ? kTopics.expand((t) => t.words).toList()
        : kTopics
              .firstWhere(
                (t) => t.name == requestedTopic,
                orElse: () => kTopics.first,
              )
              .words
              .toList();
    final allWords = kTopics.expand((t) => t.words).toList();
    source.shuffle(_rand);
    final picked = source.take(6).toList();
    final qs = <_QuizQuestion>[];
    final distractorPool = allWords.map((w) => w.word).toSet().toList();

    for (final w in picked.take(2)) {
      qs.add(
        _QuizQuestion(
          type: _QType.meaning,
          prompt: 'Which word means: "${w.meaning}"?',
          options: _makeOptions(w.word, distractorPool),
          answer: w.word,
          hint: 'Tamil: ${w.tamilMeaning}',
        ),
      );
    }
    for (final w in picked.skip(2).take(2)) {
      qs.add(
        _QuizQuestion(
          type: _QType.fillBlank,
          prompt: _blankSentence(w),
          options: _makeOptions(w.word, distractorPool),
          answer: w.word,
          hint: 'Tamil: ${w.tamilMeaning}',
        ),
      );
    }
    if (picked.length > 4) {
      final w = picked[4];
      qs.add(
        _QuizQuestion(
          type: _QType.sentence,
          prompt: 'Choose the best word to complete:\n${_blankSentence(w)}',
          options: _makeOptions(w.word, distractorPool),
          answer: w.word,
          hint: w.meaning,
        ),
      );
    }
    if (picked.isNotEmpty) {
      final matchingWord = picked.last;
      final otherMeanings =
          allWords
              .where((w) => w.word != matchingWord.word)
              .map((w) => w.meaning)
              .toSet()
              .toList()
            ..shuffle(_rand);
      final meaningOptions = <String>{
        matchingWord.meaning,
        ...otherMeanings.take(3),
      }.toList()..shuffle(_rand);
      qs.add(
        _QuizQuestion(
          type: _QType.matching,
          prompt: 'Match "${matchingWord.word}" with its meaning.',
          options: meaningOptions,
          answer: matchingWord.meaning,
          hint: 'Tamil: ${matchingWord.tamilMeaning}',
        ),
      );
    }
    final synKeys = _synPairs.keys.toList()..shuffle(_rand);
    final syn = synKeys.first;
    final synAnswer = _synPairs[syn]!;
    qs.add(
      _QuizQuestion(
        type: _QType.synonym,
        prompt: 'Choose the synonym of "$syn".',
        options: ([synAnswer, 'angry', 'slow', 'heavy']..shuffle(_rand)),
        answer: synAnswer,
      ),
    );
    final antKeys = _antPairs.keys.toList()..shuffle(_rand);
    final ant = antKeys.first;
    final antAnswer = _antPairs[ant]!;
    qs.add(
      _QuizQuestion(
        type: _QType.antonym,
        prompt: 'Choose the antonym of "$ant".',
        options: ([antAnswer, 'similar', 'bright', 'near']..shuffle(_rand)),
        answer: antAnswer,
      ),
    );

    setState(() {
      _questions = qs;
      _answers = List<String?>.filled(qs.length, null);
      _index = 0;
      _finished = false;
      _saveError = null;
    });
  }

  String _blankSentence(TopicWord word) {
    final blanked = word.example.replaceFirst(
      RegExp('\\b${RegExp.escape(word.word)}\\b', caseSensitive: false),
      '_____',
    );
    if (blanked == word.example) {
      return 'Use "${word.word}" in a sentence.\n${word.example}';
    }
    return 'Fill in the blank:\n$blanked';
  }

  List<String> _makeOptions(String answer, Iterable<String> words) {
    final distractors =
        words
            .where((word) => word.toLowerCase() != answer.toLowerCase())
            .toSet()
            .toList()
          ..shuffle(_rand);
    return <String>[answer, ...distractors.take(3)]..shuffle(_rand);
  }

  void _select(String option) {
    if (_finished || _index < 0 || _index >= _questions.length) return;
    if (!_questions[_index].options.contains(option)) return;
    setState(() => _answers[_index] = option);
  }

  Future<void> _next() async {
    if (_finished || _index < 0 || _index >= _questions.length) return;
    if (_currentAnswer == null) return;
    if (_index < _questions.length - 1) {
      setState(() => _index++);
      return;
    }
    setState(() => _finished = true);
    try {
      await _progress.recordQuiz(score: _score, total: _questions.length);
    } on Exception {
      if (mounted) {
        setState(() => _saveError = 'Your quiz result could not be saved.');
      }
    }
  }

  void _previous() {
    if (_finished || _index <= 0 || _index >= _questions.length) return;
    setState(() => _index--);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Vocabulary Quiz',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Practice meanings, matching, fill-in-the-blanks, synonyms, antonyms, and sentences.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        if (_activeTopic != null) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              InputChip(
                avatar: const Icon(Icons.category_outlined, size: 16),
                label: Text('Topic: $_activeTopic'),
                onDeleted: () {
                  setState(() => _activeTopic = null);
                  _buildQuiz();
                },
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'Daily Challenge',
                label: Text('Daily Challenge'),
              ),
              ButtonSegment(value: 'Practice', label: Text('Practice')),
            ],
            selected: {_mode},
            onSelectionChanged: (v) {
              setState(() => _mode = v.first);
              _buildQuiz();
            },
          ),
        ),
        const SizedBox(height: 16),
        if (_questions.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (_finished)
          _ResultCard(
            score: _score,
            total: _questions.length,
            onRestart: () => _buildQuiz(),
          )
        else
          _QuestionCard(
            question: _questions[_index],
            index: _index,
            total: _questions.length,
            selected: _currentAnswer,
            showAnswer: _currentAnswer != null,
            score: _score,
            onSelect: _select,
            onNext: _next,
            onPrevious: _index > 0 ? _previous : null,
          ),
        if (_saveError != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_saveError!, style: TextStyle(color: colors.error)),
          ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.showAnswer,
    required this.score,
    required this.onSelect,
    required this.onNext,
    required this.onPrevious,
  });
  final _QuizQuestion question;
  final int index;
  final int total;
  final String? selected;
  final bool showAnswer;
  final int score;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;
  final VoidCallback? onPrevious;

  String get _typeLabel => switch (question.type) {
    _QType.meaning => 'Choose the correct meaning',
    _QType.fillBlank => 'Fill in the blank',
    _QType.matching => 'Match word and meaning',
    _QType.synonym => 'Synonym',
    _QType.antonym => 'Antonym',
    _QType.sentence => 'Sentence completion',
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isCorrect = _isCorrectAnswer(selected, question.answer);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _typeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Score $score / $total',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (index + 1) / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 16),
            Text(
              'Question ${index + 1} of $total',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (question.hint != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  question.hint!,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 16),
            ...question.options.indexed.map((entry) {
              final option = entry.$2;
              final isAnswer = _isCorrectAnswer(option, question.answer);
              final isSelected = option == selected;
              Color? bg;
              Color? fg;
              IconData? icon;
              if (showAnswer && isAnswer) {
                bg = Colors.green.withValues(alpha: 0.15);
                fg = Colors.green.shade800;
                icon = Icons.check_circle;
              }
              if (showAnswer && isSelected && !isAnswer) {
                bg = colors.errorContainer;
                fg = colors.onErrorContainer;
                icon = Icons.cancel;
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: bg ?? colors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    key: ValueKey('quiz-option-${entry.$1}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onSelect(option),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? colors.primary
                              : colors.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                color: fg,
                                fontWeight:
                                    isSelected || (showAnswer && isAnswer)
                                    ? FontWeight.w700
                                    : null,
                              ),
                            ),
                          ),
                          if (icon != null) Icon(icon, color: fg, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            if (showAnswer) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isCorrect ? Colors.green : colors.error).withValues(
                    alpha: 0.08,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCorrect
                      ? 'Correct! Great work.'
                      : 'Not quite. Correct answer: ${question.answer}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isCorrect ? Colors.green.shade800 : colors.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onPrevious,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: selected == null ? null : onNext,
                    child: Text(index == total - 1 ? 'Finish' : 'Next'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.score,
    required this.total,
    required this.onRestart,
  });
  final int score;
  final int total;
  final VoidCallback onRestart;
  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (score / total * 100).round();
    final colors = Theme.of(context).colorScheme;
    final message = pct >= 80
        ? 'Excellent work!'
        : pct >= 50
        ? 'Good effort! Keep practicing.'
        : 'Keep learning — you will improve!';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.emoji_events_rounded, size: 56, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              'Quiz Complete',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              '$score / $total correct ($pct%)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onRestart,
              child: const Text('Try another quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
