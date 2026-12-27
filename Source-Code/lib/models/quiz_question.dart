/// Supported quiz practice modes in Wordiva's Practice Hub.
enum QuizMode {
  challenge8(
    '8-Question Challenge',
    'Eight varied questions mixing cloze, nuance, and tone',
    8,
  ),
  dailyMix(
    'Daily Mixed Sprint',
    'Blend context cloze, nuance precision, and tone upgrades',
    6,
  ),
  contextCloze(
    'Context Cloze',
    'Choose the most natural word to complete real conversations',
    5,
  ),
  nuanceMatch(
    'Precision & Nuance',
    'Match sharp meanings and distinguish subtle synonyms',
    5,
  ),
  toneUpgrade(
    'Tone & Clarity Upgrade',
    'Elevate flat or blunt messages into confident English',
    5,
  );

  const QuizMode(this.title, this.subtitle, this.defaultQuestionCount);

  final String title;
  final String subtitle;
  final int defaultQuestionCount;
}

/// A single interactive multiple-choice question with coaching explanation.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.mode,
    required this.prompt,
    required this.contextQuote,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.relatedWordId,
  });

  final String id;
  final QuizMode mode;
  final String prompt;
  final String contextQuote;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? relatedWordId;
}
