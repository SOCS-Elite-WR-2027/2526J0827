import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/models/user_progress.dart';

/// Persistence contract for saving and restoring learner progress offline.
abstract class ProgressStorage {
  Future<UserProgress> load(String todayDateKey);
  Future<void> save(UserProgress progress);
  Future<void> clear();
}

/// SharedPreferences-backed storage for Android and Web.
class SharedPreferencesProgressStorage implements ProgressStorage {
  static const String _storageKey = 'wordiva_user_progress_v1';

  @override
  Future<UserProgress> load(String todayDateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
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
          decoded.map((k, v) => MapEntry(k.toString(), v)),
          todayDateKey,
        );
      }
    } catch (_) {
      // Fall back to fresh progress if persisted JSON is corrupted.
    }
    return UserProgress.initial(todayDateKey);
  }

  @override
  Future<void> save(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(progress.toJson()));
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}

/// Lightweight in-memory storage used in widget and unit tests.
class InMemoryProgressStorage implements ProgressStorage {
  InMemoryProgressStorage([UserProgress? initialProgress])
      : _stored = initialProgress;

  UserProgress? _stored;

  @override
  Future<UserProgress> load(String todayDateKey) async {
    return _stored ?? UserProgress.initial(todayDateKey);
  }

  @override
  Future<void> save(UserProgress progress) async {
    _stored = progress;
  }

  @override
  Future<void> clear() async {
    _stored = null;
  }
}
