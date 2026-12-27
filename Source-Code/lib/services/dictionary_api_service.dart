import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/hive_offline_store.dart';

enum DictionaryLookupStatus { success, notFound, error }

class DictionaryLookupResult {
  const DictionaryLookupResult({
    required this.status,
    this.entry,
    this.message,
    this.fromOffline = false,
  });

  final DictionaryLookupStatus status;
  final DictionaryEntry? entry;
  final String? message;
  final bool fromOffline;

  bool get isSuccess =>
      status == DictionaryLookupStatus.success && entry != null;
}

/// Client for the free Dictionary API (https://dictionaryapi.dev).
/// Caches successful responses in memory and accepts an injectable [http.Client].
class DictionaryApiService {
  DictionaryApiService({
    http.Client? client,
    this.baseUrl = defaultBaseUrl,
    this.timeout = const Duration(seconds: 10),
    this.offlineCache,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  static const String defaultBaseUrl =
      'https://api.dictionaryapi.dev/api/v2/entries/en';
  static DictionaryApiService shared = DictionaryApiService();

  final http.Client _client;
  final bool _ownsClient;
  final String baseUrl;
  final Duration timeout;
  final HiveDictionaryCache? offlineCache;
  final Map<String, DictionaryEntry> _cache = <String, DictionaryEntry>{};

  static String normalizeWord(String word) =>
      word.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  DictionaryEntry? cached(String word) {
    final clean = normalizeWord(word);
    final hit = _cache[clean];
    if (hit != null) return hit;
    final offline = offlineCache?.get(clean);
    if (offline != null) {
      _cache[clean] = offline;
    }
    return offline;
  }

  Iterable<String> get cachedWords => {
    ..._cache.keys,
    if (offlineCache != null) ...offlineCache!.cachedWords,
  };

  Future<DictionaryLookupResult> lookup(String word) async {
    final clean = normalizeWord(word);
    if (clean.isEmpty) {
      return const DictionaryLookupResult(
        status: DictionaryLookupStatus.notFound,
        message: 'Enter a word to look up.',
      );
    }

    final hit = cached(clean);
    if (hit != null) {
      return DictionaryLookupResult(
        status: DictionaryLookupStatus.success,
        entry: hit,
        fromOffline: true,
      );
    }

    final Uri uri;
    try {
      uri = Uri.parse(
        '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/${Uri.encodeComponent(clean)}',
      );
    } catch (_) {
      return const DictionaryLookupResult(
        status: DictionaryLookupStatus.error,
        message: 'Could not build dictionary request.',
      );
    }

    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode == 404) {
        return DictionaryLookupResult(
          status: DictionaryLookupStatus.notFound,
          message: 'No dictionary entry found for "$clean".',
        );
      }
      if (response.statusCode != 200) {
        return DictionaryLookupResult(
          status: DictionaryLookupStatus.error,
          message: 'Dictionary API returned status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List || decoded.isEmpty) {
        return const DictionaryLookupResult(
          status: DictionaryLookupStatus.error,
          message: 'Unexpected response from Dictionary API.',
        );
      }

      final entries = decoded
          .whereType<Map>()
          .map(
            (e) => DictionaryEntry.fromJson(e.map((k, v) => MapEntry('$k', v))),
          )
          .where((e) => e.meanings.isNotEmpty)
          .toList();

      if (entries.isEmpty) {
        return const DictionaryLookupResult(
          status: DictionaryLookupStatus.error,
          message: 'Dictionary response contained no definitions.',
        );
      }

      final entry = entries.first;
      _cache[clean] = entry;
      if (offlineCache != null) {
        try {
          await offlineCache!.put(clean, entry);
        } catch (_) {
          // Keep the in-memory result even if offline persistence fails.
        }
      }
      return DictionaryLookupResult(
        status: DictionaryLookupStatus.success,
        entry: entry,
      );
    } on TimeoutException {
      return const DictionaryLookupResult(
        status: DictionaryLookupStatus.error,
        message: 'Dictionary lookup timed out. Check your connection.',
      );
    } catch (e) {
      return DictionaryLookupResult(
        status: DictionaryLookupStatus.error,
        message: 'Dictionary lookup failed: $e',
      );
    }
  }

  void dispose() {
    if (_ownsClient) _client.close();
    _cache.clear();
  }
}
