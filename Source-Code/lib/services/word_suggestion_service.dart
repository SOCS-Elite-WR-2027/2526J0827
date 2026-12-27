import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wordiva/data/vocabulary_bank.dart';
import 'package:wordiva/services/dictionary_api_service.dart';

class WordSuggestion {
  const WordSuggestion({required this.word, this.score = 0});

  final String word;
  final int score;
}

/// Word completion and spelling correction backed by the free Datamuse API,
/// with an offline fallback over the built-in lexicon and cached lookups.
class WordSuggestionService {
  WordSuggestionService({
    http.Client? client,
    this.baseUrl = defaultBaseUrl,
    this.timeout = const Duration(seconds: 6),
    DictionaryApiService? dictionaryService,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _dictionaryService = dictionaryService ?? DictionaryApiService.shared;

  static const String defaultBaseUrl = 'https://api.datamuse.com';

  final http.Client _client;
  final bool _ownsClient;
  final String baseUrl;
  final Duration timeout;
  final DictionaryApiService _dictionaryService;
  final Map<String, List<WordSuggestion>> _cache = {};

  Future<List<WordSuggestion>> suggestionsForPrefix(
    String prefix, {
    int limit = 8,
  }) async {
    final clean = DictionaryApiService.normalizeWord(prefix);
    if (clean.isEmpty || clean.length < 2) return const [];
    final cacheKey = 'prefix:$clean:$limit';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/sug?s=${Uri.encodeComponent(clean)}',
    );
    final result = await _fetch(uri, limit);
    final suggestions = result.isNotEmpty
        ? result
        : localSuggestions(clean, limit: limit);
    _cache[cacheKey] = suggestions;
    return suggestions;
  }

  Future<List<WordSuggestion>> spellingCorrections(
    String word, {
    int limit = 5,
  }) async {
    final clean = DictionaryApiService.normalizeWord(word);
    if (clean.isEmpty) return const [];
    final cacheKey = 'spelling:$clean:$limit';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/words?sp=${Uri.encodeComponent(clean)}&max=$limit',
    );
    final result = await _fetch(uri, limit);
    final filtered = result
        .where((s) => s.word.toLowerCase() != clean)
        .take(limit)
        .toList();
    final suggestions = filtered.isNotEmpty
        ? filtered
        : localSuggestions(
            clean,
            limit: limit,
          ).where((s) => s.word.toLowerCase() != clean).take(limit).toList();
    _cache[cacheKey] = suggestions;
    return suggestions;
  }

  List<WordSuggestion> localSuggestions(String query, {int limit = 8}) {
    final clean = DictionaryApiService.normalizeWord(query);
    if (clean.isEmpty) return const [];

    final candidates = <String>{
      ...VocabularyBank.entries.map((e) => e.word),
      ..._dictionaryService.cachedWords,
    };

    final scored =
        candidates
            .map((word) {
              final lower = word.toLowerCase();
              final distance = _levenshtein(clean, lower);
              final prefixBonus = lower.startsWith(clean) ? -2 : 0;
              return WordSuggestion(word: word, score: distance + prefixBonus);
            })
            .where((s) => s.score <= 4)
            .toList()
          ..sort((a, b) {
            final byScore = a.score.compareTo(b.score);
            return byScore != 0 ? byScore : a.word.compareTo(b.word);
          });

    return scored.take(limit).toList();
  }

  Future<List<WordSuggestion>> _fetch(Uri uri, int limit) async {
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) return const [];
      final decoded = jsonDecode(response.body);
      if (decoded is! List) return const [];

      final seen = <String>{};
      final result = <WordSuggestion>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final word = '${item['word'] ?? ''}'.trim().toLowerCase();
        if (!RegExp(r'^[a-z][a-z-]*$').hasMatch(word) || !seen.add(word)) {
          continue;
        }
        final rawScore = item['score'];
        final score = rawScore is num ? rawScore.toInt() : 0;
        result.add(WordSuggestion(word: word, score: score));
        if (result.length >= limit) break;
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final current = <int>[i];
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        final insert = current[j - 1] + 1;
        final delete = previous[j] + 1;
        final replace = previous[j - 1] + cost;
        current.add(
          insert < delete
              ? (insert < replace ? insert : replace)
              : (delete < replace ? delete : replace),
        );
      }
      previous = current;
    }
    return previous.last;
  }

  void dispose() {
    if (_ownsClient) _client.close();
    _cache.clear();
  }
}
