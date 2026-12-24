import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wordiva/models/dictionary_entry.dart';

class WordNotFoundException implements Exception {
  const WordNotFoundException(this.word);
  final String word;
}

class DictionaryService {
  DictionaryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 15);

  Future<DictionaryEntry> lookup(String word) async {
    final normalized = word.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(word, 'word', 'A word is required.');
    }

    final uri = Uri.https(
      'api.dictionaryapi.dev',
      '/api/v2/entries/en/${Uri.encodeComponent(normalized)}',
    );
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode == 404) {
      throw WordNotFoundException(normalized);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Dictionary service returned HTTP ${response.statusCode}.',
        uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('The dictionary returned an unexpected response.');
    }
    final entries = decoded
        .whereType<Map<String, dynamic>>()
        .map(DictionaryEntry.fromJson)
        .where((entry) => entry.word.isNotEmpty && entry.meanings.isNotEmpty)
        .toList();
    if (entries.isEmpty) {
      throw const FormatException(
        'The dictionary entry did not contain meanings.',
      );
    }
    return DictionaryEntry(
      word: entries.first.word,
      phonetic: entries
          .map((entry) => entry.phonetic)
          .firstWhere(
            (phonetic) => phonetic?.isNotEmpty == true,
            orElse: () => null,
          ),
      phonetics: entries.expand((entry) => entry.phonetics).toList(),
      meanings: entries.expand((entry) => entry.meanings).toList(),
    );
  }

  Future<List<String>> suggestions(String query, {int limit = 6}) async {
    final normalized = query.trim();
    if (normalized.length < 2) return const [];
    final uri = Uri.https('api.datamuse.com', '/sug', {
      's': normalized,
      'max': '$limit',
    });
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Suggestion service returned HTTP ${response.statusCode}.',
        uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('The suggestion service returned an unexpected response.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map((item) => item['word'])
        .whereType<String>()
        .where((word) => word.isNotEmpty)
        .toList();
  }

  void close() => _client.close();
}

String networkErrorMessage(Object error) {
  if (error is TimeoutException) {
    return 'The dictionary took too long to respond. Check your connection and try again.';
  }
  if (error is http.ClientException) {
    return 'Unable to connect to the dictionary. Check your internet connection and try again.';
  }
  return 'The dictionary could not be loaded. Please try again.';
}
