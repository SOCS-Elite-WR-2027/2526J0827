import '../models/practice_question.dart';
import '../models/word_item.dart';
import 'seed_questions.dart';
import 'seed_words.dart';

/// Read-only offline repository for Wordiva vocabulary and quizzes.
class WordRepository {
  const WordRepository({
    this.words = seedWords,
    this.questions = seedQuestions,
  });

  final List<WordItem> words;
  final List<PracticeQuestion> questions;

  /// Deterministically picks the daily word for the given local calendar date.
  WordItem dailyWordFor(DateTime date) {
    final dayNumber = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return words[dayNumber.abs() % words.length];
  }

  /// Finds a word by its stable identifier.
  WordItem? wordById(String id) {
    for (final word in words) {
      if (word.id == id) return word;
    }
    return null;
  }

  /// Returns words matching optional search query, topic, and difficulty filters.
  List<WordItem> filterWords({
    String query = '',
    WordTopic? topic,
    WordDifficulty? difficulty,
  }) {
    final trimmed = query.trim().toLowerCase();
    return words.where((item) {
      if (topic != null && item.topic != topic) return false;
      if (difficulty != null && item.difficulty != difficulty) return false;
      if (trimmed.isEmpty) return true;
      return item.word.toLowerCase().contains(trimmed) ||
          item.simpleMeaning.toLowerCase().contains(trimmed) ||
          item.topic.label.toLowerCase().contains(trimmed) ||
          item.synonyms.any((s) => s.toLowerCase().contains(trimmed));
    }).toList();
  }

  /// Returns all words in the specified topic.
  List<WordItem> wordsForTopic(WordTopic topic) =>
      words.where((w) => w.topic == topic).toList();

  /// Returns all practice questions for the specified topic.
  List<PracticeQuestion> questionsForTopic(WordTopic topic) =>
      questions.where((q) => q.topic == topic).toList();
}
