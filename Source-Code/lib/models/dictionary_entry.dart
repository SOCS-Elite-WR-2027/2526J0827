class DictionaryDefinition {
  const DictionaryDefinition({
    required this.definition,
    this.example,
    this.synonyms = const <String>[],
    this.antonyms = const <String>[],
  });

  final String definition;
  final String? example;
  final List<String> synonyms;
  final List<String> antonyms;

  factory DictionaryDefinition.fromJson(Map<String, dynamic> json) {
    return DictionaryDefinition(
      definition: (json['definition'] as String? ?? '').trim(),
      example: (json['example'] as String?)?.trim(),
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

class DictionaryMeaning {
  const DictionaryMeaning({
    required this.partOfSpeech,
    required this.definitions,
    this.synonyms = const <String>[],
    this.antonyms = const <String>[],
  });

  final String partOfSpeech;
  final List<DictionaryDefinition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  factory DictionaryMeaning.fromJson(Map<String, dynamic> json) {
    final rawDefinitions = json['definitions'];
    final definitions = rawDefinitions is List
        ? rawDefinitions
              .whereType<Map>()
              .map(
                (e) => DictionaryDefinition.fromJson(
                  e.map((k, v) => MapEntry('$k', v)),
                ),
              )
              .where((d) => d.definition.isNotEmpty)
              .toList()
        : const <DictionaryDefinition>[];

    return DictionaryMeaning(
      partOfSpeech: (json['partOfSpeech'] as String? ?? '').trim(),
      definitions: definitions,
      synonyms: _stringList(json['synonyms']),
      antonyms: _stringList(json['antonyms']),
    );
  }

  Map<String, dynamic> toJson() => {
    'partOfSpeech': partOfSpeech,
    'definitions': definitions.map((d) => d.toJson()).toList(),
    'synonyms': synonyms,
    'antonyms': antonyms,
  };
}

class DictionaryPhonetic {
  const DictionaryPhonetic({this.text, this.audio});

  final String? text;
  final String? audio;

  factory DictionaryPhonetic.fromJson(Map<String, dynamic> json) {
    final text = (json['text'] as String?)?.trim();
    final audio = (json['audio'] as String?)?.trim();
    return DictionaryPhonetic(
      text: text?.isEmpty == true ? null : text,
      audio: audio?.isEmpty == true ? null : audio,
    );
  }

  Map<String, dynamic> toJson() => {'text': text, 'audio': audio};
}

class DictionaryEntry {
  const DictionaryEntry({
    required this.word,
    this.phonetic,
    this.phonetics = const <DictionaryPhonetic>[],
    this.meanings = const <DictionaryMeaning>[],
    this.sourceUrls = const <String>[],
  });

  final String word;
  final String? phonetic;
  final List<DictionaryPhonetic> phonetics;
  final List<DictionaryMeaning> meanings;
  final List<String> sourceUrls;

  String? get displayPhonetic {
    final direct = phonetic?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    for (final item in phonetics) {
      if (item.text != null) return item.text;
    }
    return null;
  }

  String? get audioUrl {
    for (final item in phonetics) {
      if (item.audio != null) return item.audio;
    }
    return null;
  }

  List<String> get synonyms {
    final seen = <String>{};
    final result = <String>[];
    for (final meaning in meanings) {
      for (final value in [
        ...meaning.synonyms,
        ...meaning.definitions.expand((d) => d.synonyms),
      ]) {
        if (seen.add(value.toLowerCase())) result.add(value);
      }
    }
    return result;
  }

  List<String> get antonyms {
    final seen = <String>{};
    final result = <String>[];
    for (final meaning in meanings) {
      for (final value in [
        ...meaning.antonyms,
        ...meaning.definitions.expand((d) => d.antonyms),
      ]) {
        if (seen.add(value.toLowerCase())) result.add(value);
      }
    }
    return result;
  }

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final rawPhonetics = json['phonetics'];
    final phonetics = rawPhonetics is List
        ? rawPhonetics
              .whereType<Map>()
              .map(
                (e) => DictionaryPhonetic.fromJson(
                  e.map((k, v) => MapEntry('$k', v)),
                ),
              )
              .toList()
        : const <DictionaryPhonetic>[];

    final rawMeanings = json['meanings'];
    final meanings = rawMeanings is List
        ? rawMeanings
              .whereType<Map>()
              .map(
                (e) => DictionaryMeaning.fromJson(
                  e.map((k, v) => MapEntry('$k', v)),
                ),
              )
              .where((m) => m.definitions.isNotEmpty)
              .toList()
        : const <DictionaryMeaning>[];

    final rawSources = json['sourceUrls'];
    final sourceUrls = rawSources is List
        ? rawSources.map((e) => '$e').where((e) => e.isNotEmpty).toList()
        : const <String>[];

    return DictionaryEntry(
      word: (json['word'] as String? ?? '').trim(),
      phonetic: json['phonetic'] as String?,
      phonetics: phonetics,
      meanings: meanings,
      sourceUrls: sourceUrls,
    );
  }

  Map<String, dynamic> toJson() => {
    'word': word,
    'phonetic': phonetic,
    'phonetics': phonetics.map((p) => p.toJson()).toList(),
    'meanings': meanings.map((m) => m.toJson()).toList(),
    'sourceUrls': sourceUrls,
  };
}

List<String> _stringList(dynamic raw) {
  if (raw is List) {
    return raw.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
  }
  if (raw is String) {
    return raw
        .split(RegExp(r'[,\s]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const <String>[];
}
