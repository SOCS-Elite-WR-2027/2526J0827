import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/models/user_progress.dart';
import 'package:wordiva/services/progress_storage.dart';

/// Hive-backed offline persistence for learner progress, favorites,
/// search history, and previously fetched dictionary entries.
class HiveOfflineStore {
  HiveOfflineStore(this._progressBox, this._dictionaryBox);

  static const String progressBoxName = 'wordiva_progress';
  static const String dictionaryBoxName = 'wordiva_dictionary';
  static const String progressKey = 'user_progress_v1';
  static const String dictionaryPrefix = 'entry:';

  static HiveOfflineStore? _instance;

  static Future<HiveOfflineStore> open({String? directory}) async {
    if (_instance != null) return _instance!;
    if (directory != null) {
      Hive.init(directory);
    } else {
      await Hive.initFlutter();
    }
    final progress = await Hive.openBox<String>(progressBoxName);
    final dictionary = await Hive.openBox<String>(dictionaryBoxName);
    _instance = HiveOfflineStore(progress, dictionary);
    return _instance!;
  }

  final Box<String> _progressBox;
  final Box<String> _dictionaryBox;

  ProgressStorage get progressStorage => HiveProgressStorage(_progressBox);
  HiveDictionaryCache get dictionaryCache =>
      HiveDictionaryCache(_dictionaryBox);

  Future<void> close() async {
    await _progressBox.close();
    await _dictionaryBox.close();
    _instance = null;
  }
}

class HiveProgressStorage implements ProgressStorage {
  HiveProgressStorage(this._box);

  final Box<String> _box;

  @override
  Future<UserProgress> load(String todayDateKey) async {
    final raw = _box.get(HiveOfflineStore.progressKey);
    if (raw == null || raw.isEmpty) {
      return UserProgress.initial(todayDateKey);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProgress.fromJson(decoded, todayDateKey);
      }
      if (decoded is Map) {
        return UserProgress.fromJson(
          decoded.map((k, v) => MapEntry('$k', v)),
          todayDateKey,
        );
      }
    } catch (_) {
      // Fall back to fresh progress if cached JSON is corrupted.
    }
    return UserProgress.initial(todayDateKey);
  }

  @override
  Future<void> save(UserProgress progress) async {
    await _box.put(HiveOfflineStore.progressKey, jsonEncode(progress.toJson()));
  }

  @override
  Future<void> clear() async {
    await _box.delete(HiveOfflineStore.progressKey);
  }
}

class HiveDictionaryCache {
  HiveDictionaryCache(this._box);

  final Box<String> _box;

  static String keyFor(String word) =>
      '${HiveOfflineStore.dictionaryPrefix}'
      '${word.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}';

  DictionaryEntry? get(String word) {
    final raw = _box.get(keyFor(word));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return DictionaryEntry.fromJson(decoded);
      }
      if (decoded is Map) {
        return DictionaryEntry.fromJson(
          decoded.map((k, v) => MapEntry('$k', v)),
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> put(String word, DictionaryEntry entry) async {
    await _box.put(keyFor(word), jsonEncode(entry.toJson()));
  }

  Iterable<String> get cachedWords => _box.keys
      .whereType<String>()
      .where((key) => key.startsWith(HiveOfflineStore.dictionaryPrefix))
      .map((key) => key.substring(HiveOfflineStore.dictionaryPrefix.length));

  Future<void> clear() => _box.clear();
}
