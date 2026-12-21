/// Topics used to organize everyday words and practice quizzes.
enum WordTopic {
  everydayConversation('Everyday Conversation'),
  workplace('Workplace'),
  travel('Travel'),
  social('Social & Relationships'),
  clarity('Clarity & Expression'),
  academic('Academic');

  const WordTopic(this.label);
  final String label;
}

/// Learner difficulty level for a word.
enum WordDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const WordDifficulty(this.label);
  final String label;
}

/// An everyday conversation example illustrating how to use a word.
class UsageExample {
  const UsageExample({
    required this.context,
    required this.sentence,
    required this.note,
  });

  final String context;
  final String sentence;
  final String note;
}

/// Core vocabulary model for Wordiva.
class WordItem {
  const WordItem({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.topic,
    required this.difficulty,
    required this.simpleMeaning,
    required this.everydayTip,
    required this.examples,
    required this.synonyms,
    required this.antonyms,
  });

  final String id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final WordTopic topic;
  final WordDifficulty difficulty;
  final String simpleMeaning;
  final String everydayTip;
  final List<UsageExample> examples;
  final List<String> synonyms;
  final List<String> antonyms;
}
