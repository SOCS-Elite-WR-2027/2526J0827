import 'package:material_ui/material_ui.dart';

import '../data/word_repository.dart';
import '../models/user_progress.dart';
import '../models/word_item.dart';
import '../services/local_storage_service.dart';

/// Shared application state controller for Wordiva.
class AppController extends ChangeNotifier {
  AppController({
    WordRepository? repository,
    LocalStorageService? storage,
    DateTime Function()? nowProvider,
  })  : _repository = repository ?? const WordRepository(),
        _storage = storage ?? InMemoryStorageService(),
        _nowProvider = nowProvider ?? DateTime.now;

  final WordRepository _repository;
  final LocalStorageService _storage;
  final DateTime Function() _nowProvider;

  UserProgress _progress = const UserProgress();
  bool _isLoaded = false;

  WordRepository get repository => _repository;
  UserProgress get progress => _progress;
  bool get isLoaded => _isLoaded;
  ThemeMode get themeMode => _progress.themeMode;
  int get dailyGoal => _progress.dailyGoal;
  int get streakDays => _progress.streakDays;

  WordItem get todayWord => _repository.dailyWordFor(_nowProvider());

  int get learnedTodayCount {
    final todayKey = _dateKey(_nowProvider());
    return _progress.learnedTodayDate == todayKey ? _progress.learnedTodayCount : 0;
  }

  bool isSaved(String wordId) => _progress.savedWordIds.contains(wordId);
  bool isLearned(String wordId) => _progress.learnedWordIds.contains(wordId);

  List<WordItem> get savedWords =>
      _repository.words.where((w) => _progress.savedWordIds.contains(w.id)).toList();

  List<WordItem> get recentQuizWords => savedWords;

  /// Best percentage score (0..1) achieved for a topic, or null if not yet attempted.
  double? bestScoreForTopic(WordTopic topic) {
    double? best;
    for (final attempt in _progress.quizAttempts) {
      if (attempt.topic != topic) continue;
      final score = attempt.accuracy;
      if (best == null || score > best) {
        best = score;
      }
    }
    return best;
  }

  int attemptCountForTopic(WordTopic topic) =>
      _progress.quizAttempts.where((a) => a.topic == topic).length;

  Future<void> load() async {
    _progress = await _storage.loadProgress();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _progress = _progress.copyWith(themeMode: mode);
    await _persist();
  }

  Future<void> setDailyGoal(int goal) async {
    _progress = _progress.copyWith(dailyGoal: goal.clamp(1, 10));
    await _persist();
  }

  Future<void> toggleSaved(String wordId) async {
    final next = Set<String>.from(_progress.savedWordIds);
    if (!next.remove(wordId)) {
      next.add(wordId);
    }
    _progress = _progress.copyWith(savedWordIds: next);
    await _persist();
  }

  Future<void> toggleLearned(String wordId) async {
    final next = Set<String>.from(_progress.learnedWordIds);
    final now = _nowProvider();
    final todayKey = _dateKey(now);

    if (next.remove(wordId)) {
      final adjustedToday =
          _progress.learnedTodayDate == todayKey && _progress.learnedTodayCount > 0
              ? _progress.learnedTodayCount - 1
              : _progress.learnedTodayCount;
      _progress = _progress.copyWith(
        learnedWordIds: next,
        learnedTodayCount: adjustedToday,
      );
    } else {
      next.add(wordId);
      final streak = _nextStreak(now);
      final nextTodayCount =
          _progress.learnedTodayDate == todayKey ? _progress.learnedTodayCount + 1 : 1;
      _progress = _progress.copyWith(
        learnedWordIds: next,
        streakDays: streak,
        lastStudiedDate: todayKey,
        learnedTodayDate: todayKey,
        learnedTodayCount: nextTodayCount,
      );
    }
    await _persist();
  }

  Future<void> recordQuizAttempt({
    required WordTopic topic,
    required int score,
    required int total,
  }) async {
    final now = _nowProvider();
    final todayKey = _dateKey(now);
    final attempt = QuizAttempt(
      id: 'q_${now.microsecondsSinceEpoch}',
      topic: topic,
      score: score,
      total: total,
      completedAt: now,
    );
    final updatedAttempts = <QuizAttempt>[attempt, ..._progress.quizAttempts];
    if (updatedAttempts.length > 30) {
      updatedAttempts.removeRange(30, updatedAttempts.length);
    }
    _progress = _progress.copyWith(
      quizAttempts: updatedAttempts,
      streakDays: _nextStreak(now),
      lastStudiedDate: todayKey,
    );
    await _persist();
  }

  Future<void> resetProgress() async {
    final keptTheme = _progress.themeMode;
    _progress = UserProgress(themeMode: keptTheme);
    await _storage.saveProgress(_progress);
    notifyListeners();
  }

  int _nextStreak(DateTime now) {
    final todayKey = _dateKey(now);
    if (_progress.lastStudiedDate == todayKey) {
      return _progress.streakDays == 0 ? 1 : _progress.streakDays;
    }
    final yesterdayKey = _dateKey(now.subtract(const Duration(days: 1)));
    if (_progress.lastStudiedDate == yesterdayKey) {
      return _progress.streakDays + 1;
    }
    return 1;
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _persist() async {
    await _storage.saveProgress(_progress);
    notifyListeners();
  }
}
