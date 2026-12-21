import 'word_item.dart';

/// Supported practice question formats.
enum QuestionType {
  meaningChoice,
  contextBlank,
}

/// A topic-based practice question for checking understanding.
class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.wordId,
    required this.topic,
    required this.type,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String wordId;
  final WordTopic topic;
  final QuestionType type;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
