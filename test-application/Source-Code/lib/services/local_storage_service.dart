import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_progress.dart';

/// Abstraction for offline progress storage.
abstract class LocalStorageService {
  Future<UserProgress> loadProgress();
  Future<void> saveProgress(UserProgress progress);
  Future<void> clearProgress();
}

/// Default in-memory storage used in tests and previews.
class InMemoryStorageService implements LocalStorageService {
  UserProgress _cached = const UserProgress();

  @override
  Future<UserProgress> loadProgress() async => _cached;

  @override
  Future<void> saveProgress(UserProgress progress) async {
    _cached = progress;
  }

  @override
  Future<void> clearProgress() async {
    _cached = const UserProgress();
  }
}

/// Offline-first storage backed by SharedPreferences on Android and Web.
class SharedPreferencesStorageService implements LocalStorageService {
  static const String _progressKey = 'wordiva_user_progress_v1';

  @override
  Future<UserProgress> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_progressKey);
    if (raw == null || raw.isEmpty) {
      return const UserProgress();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProgress.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to empty progress if stored data is malformed.
    }
    return const UserProgress();
  }

  @override
  Future<void> saveProgress(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_progressKey, jsonEncode(progress.toJson()));
  }

  @override
  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
  }
}
