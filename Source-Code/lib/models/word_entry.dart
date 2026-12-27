/// CEFR proficiency levels supported across Wordiva's vocabulary curriculum.
enum CefrLevel {
  b1('B1', 'Intermediate'),
  b2('B2', 'Upper-Intermediate'),
  c1('C1', 'Advanced'),
  c2('C2', 'Mastery');

  const CefrLevel(this.code, this.title);

  final String code;
  final String title;
}

/// Curated learning categories for filtering and topical study.
enum WordCategory {
  workplace('Workplace', 'Clear, credible language for meetings and emails'),
  everyday('Everyday', 'Natural expressions for fluid daily conversations'),
  persuasion('Persuasion', 'High-impact framing for pitching and influencing'),
  idioms('Idioms & Phrasal', 'Natural multi-word expressions native speakers rely on'),
  academic('Precision', 'Sharp analytical words for writing and synthesis');

  const WordCategory(this.label, this.description);

  final String label;
  final String description;
}

/// Spaced-repetition mastery stage for an individual vocabulary entry.
enum MasteryStatus {
  unseen('New', 0, 5),
  learning('Learning', 1, 10),
  familiar('Familiar', 2, 15),
  mastered('Mastered', 3, 25);

  const MasteryStatus(this.label, this.tier, this.xpValue);

  final String label;
  final int tier;
  final int xpValue;

  static MasteryStatus fromName(String? raw) {
    return MasteryStatus.values.firstWhere(
      (status) => status.name == raw,
      orElse: () => MasteryStatus.unseen,
    );
  }
}

/// Contextual sentence pairing a real-world label with an example usage.
class WordExample {
  const WordExample({
    required this.contextLabel,
    required this.sentence,
  });

  final String contextLabel;
  final String sentence;
}

/// Complete vocabulary and communication-focused word record.
class WordEntry {
  const WordEntry({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.syllables,
    required this.stressedSyllableIndex,
    required this.partOfSpeech,
    required this.cefr,
    required this.category,
    required this.definition,
    required this.plainEnglish,
    required this.upgradeFrom,
    required this.upgradeTo,
    required this.collocations,
    required this.examples,
    required this.nuanceTip,
    required this.synonyms,
  });

  final String id;
  final String word;
  final String phonetic;
  final List<String> syllables;
  final int stressedSyllableIndex;
  final String partOfSpeech;
  final CefrLevel cefr;
  final WordCategory category;
  final String definition;
  final String plainEnglish;
  final String upgradeFrom;
  final String upgradeTo;
  final List<String> collocations;
  final List<WordExample> examples;
  final String nuanceTip;
  final List<String> synonyms;

  String get syllableText => syllables.join(' · ');
}
