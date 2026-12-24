import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/models/dictionary_entry.dart';

class VocabularyStorage {
  static const _historyKey = 'wordiva_recent_searches_v1';
  static const _favoritesKey = 'wordiva_favorites_v1';
  static const _cacheKey = 'wordiva_dictionary_cache_v1';
  static const _cacheUpdatedKey = 'wordiva_dictionary_cache_updated_v1';

  Future<List<String>> loadHistory() async {
    final preferences = await SharedPreferences.getInstance();
    return List<String>.from(
      preferences.getStringList(_historyKey) ?? const [],
    );
  }

  Future<void> addHistory(String word) async {
    final preferences = await SharedPreferences.getInstance();
    final history = List<String>.from(
      preferences.getStringList(_historyKey) ?? const [],
    );
    history.removeWhere((item) => item.toLowerCase() == word.toLowerCase());
    history.insert(0, word);
    await preferences.setStringList(_historyKey, history.take(20).toList());
  }

  Future<void> clearHistory() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_historyKey);
  }

  Future<List<DictionaryEntry>> loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_favoritesKey);
    if (stored == null) return [];
    final decoded = jsonDecode(stored);
    if (decoded is! List) {
      throw const FormatException('Saved words could not be read.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(DictionaryEntry.fromJson)
        .toList(growable: true);
  }

  Future<void> toggleFavorite(DictionaryEntry entry) async {
    final preferences = await SharedPreferences.getInstance();
    final favorites = await loadFavorites();
    final index = favorites.indexWhere(
      (item) => item.word.toLowerCase() == entry.word.toLowerCase(),
    );
    if (index >= 0) {
      favorites.removeAt(index);
    } else {
      favorites.insert(0, entry);
    }
    await preferences.setString(
      _favoritesKey,
      jsonEncode(favorites.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> removeFavorite(String word) async {
    final preferences = await SharedPreferences.getInstance();
    final favorites = await loadFavorites();
    favorites.removeWhere(
      (item) => item.word.toLowerCase() == word.toLowerCase(),
    );
    await preferences.setString(
      _favoritesKey,
      jsonEncode(favorites.map((item) => item.toJson()).toList()),
    );
  }

  Future<bool> isFavorite(String word) async {
    final favorites = await loadFavorites();
    return favorites.any(
      (item) => item.word.toLowerCase() == word.toLowerCase(),
    );
  }

  Future<DictionaryEntry?> loadCachedEntry(String word) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_cacheKey);
    if (stored == null) return null;
    final cache = jsonDecode(stored);
    if (cache is! Map<String, dynamic>) {
      throw const FormatException(
        'The saved dictionary cache could not be read.',
      );
    }
    final entry = cache[word.trim().toLowerCase()];
    if (entry is! Map<String, dynamic>) return null;
    return DictionaryEntry.fromJson(entry);
  }

  Future<bool> isCacheFresh(
    String word, {
    Duration maxAge = const Duration(hours: 24),
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_cacheUpdatedKey);
    if (stored == null) return false;
    final decoded = jsonDecode(stored);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'The dictionary cache dates could not be read.',
      );
    }
    final value = decoded[word.trim().toLowerCase()];
    if (value is! String) return false;
    final updatedAt = DateTime.tryParse(value);
    if (updatedAt == null) {
      throw const FormatException('A dictionary cache date is invalid.');
    }
    final age = DateTime.now().difference(updatedAt);
    return !age.isNegative && age < maxAge;
  }

  Future<void> cacheEntry(DictionaryEntry entry) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_cacheKey);
    final decoded = stored == null ? <String, dynamic>{} : jsonDecode(stored);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'The saved dictionary cache could not be read.',
      );
    }
    final updatedStored = preferences.getString(_cacheUpdatedKey);
    final updatedDecoded = updatedStored == null
        ? <String, dynamic>{}
        : jsonDecode(updatedStored);
    if (updatedDecoded is! Map<String, dynamic>) {
      throw const FormatException(
        'The dictionary cache dates could not be read.',
      );
    }
    final key = entry.word.trim().toLowerCase();
    decoded[key] = entry.toJson();
    updatedDecoded[key] = DateTime.now().toIso8601String();
    // keep cache bounded
    if (decoded.length > 200) {
      final keys = decoded.keys.toList();
      for (final k in keys.take(decoded.length - 200)) {
        decoded.remove(k);
        updatedDecoded.remove(k);
      }
    }
    await preferences.setString(_cacheKey, jsonEncode(decoded));
    await preferences.setString(_cacheUpdatedKey, jsonEncode(updatedDecoded));
  }
}
