class WordDefinition {
  const WordDefinition({
    required this.definition,
    this.example,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  final String definition;
  final String? example;
  final List<String> synonyms;
  final List<String> antonyms;

  factory WordDefinition.fromJson(Map<String, dynamic> json) {
    return WordDefinition(
      definition: json['definition'] as String? ?? '',
      example: json['example'] as String?,
      synonyms: _stringList(json['synonyms']),
      antonyms: _stringList(json['antonyms']),
    );
  }

  Map<String, dynamic> toJson() => {
        'definition': definition,
        'example': example,
        'synonyms': synonyms,
        'antonyms': antonyms,
      };
}

class WordMeaning {
  const WordMeaning({
    required this.partOfSpeech,
    required this.definitions,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  final String partOfSpeech;
  final List<WordDefinition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  factory WordMeaning.fromJson(Map<String, dynamic> json) {
    final definitions = json['definitions'] as List<dynamic>? ?? [];
    return WordMeaning(
      partOfSpeech: json['partOfSpeech'] as String? ?? '',
      definitions: definitions
          .whereType<Map<String, dynamic>>()
          .map(WordDefinition.fromJson)
          .where((definition) => definition.definition.isNotEmpty)
          .toList(),
      synonyms: _stringList(json['synonyms']),
      antonyms: _stringList(json['antonyms']),
    );
  }

  Map<String, dynamic> toJson() => {
        'partOfSpeech': partOfSpeech,
        'definitions': definitions.map((definition) => definition.toJson()).toList(),
        'synonyms': synonyms,
        'antonyms': antonyms,
      };
}

class WordPhonetic {
  const WordPhonetic({this.text, this.audio});

  final String? text;
  final String? audio;

  factory WordPhonetic.fromJson(Map<String, dynamic> json) => WordPhonetic(
        text: json['text'] as String?,
        audio: json['audio'] as String?,
      );

  Map<String, dynamic> toJson() => {'text': text, 'audio': audio};
}

class DictionaryEntry {
  const DictionaryEntry({
    required this.word,
    required this.meanings,
    this.phonetic,
    this.phonetics = const [],
  });

  final String word;
  final String? phonetic;
  final List<WordPhonetic> phonetics;
  final List<WordMeaning> meanings;

  String? get audioUrl {
    for (final item in phonetics) {
      final audio = item.audio;
      if (audio != null && audio.isNotEmpty) return audio;
    }
    return null;
  }

  List<String> get synonyms => _unique([
        for (final meaning in meanings)
          ...meaning.synonyms,
        for (final meaning in meanings)
          for (final definition in meaning.definitions) ...definition.synonyms,
      ]);

  List<String> get antonyms => _unique([
        for (final meaning in meanings)
          ...meaning.antonyms,
        for (final meaning in meanings)
          for (final definition in meaning.definitions) ...definition.antonyms,
      ]);

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final meanings = json['meanings'] as List<dynamic>? ?? [];
    final phonetics = json['phonetics'] as List<dynamic>? ?? [];
    return DictionaryEntry(
      word: json['word'] as String? ?? '',
      phonetic: json['phonetic'] as String?,
      phonetics: phonetics
          .whereType<Map<String, dynamic>>()
          .map(WordPhonetic.fromJson)
          .toList(),
      meanings: meanings
          .whereType<Map<String, dynamic>>()
          .map(WordMeaning.fromJson)
          .where((meaning) => meaning.definitions.isNotEmpty)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'word': word,
        'phonetic': phonetic,
        'phonetics': phonetics.map((item) => item.toJson()).toList(),
        'meanings': meanings.map((meaning) => meaning.toJson()).toList(),
      };
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList();
}

List<String> _unique(Iterable<String> values) =>
    values.toSet().toList(growable: false);

