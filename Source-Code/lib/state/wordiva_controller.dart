import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/utils/date_key.dart';
import 'package:wordiva/data/scenario_bank.dart';
import 'package:wordiva/data/vocabulary_bank.dart';
import 'package:wordiva/models/communication_scenario.dart';
import 'package:wordiva/models/user_progress.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/services/progress_storage.dart';

/// Central application controller managing vocabulary mastery, scenarios,
/// daily streaks, quizzes, and Material 3 theme preferences.
class WordivaController extends ChangeNotifier {
  WordivaController({required this._storage, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _progress = UserProgress.initial(
        formatDateKey((clock ?? DateTime.now)()),
      );

  final ProgressStorage _storage;
  final DateTime Function() _clock;

  UserProgress _progress;
  bool _initialized = false;

  bool get isInitialized => _initialized;
  UserProgress get progress => _progress;
  ThemeMode get themeMode => _progress.themeMode;
  int get dailyGoalWords => _progress.dailyGoalWords;
  int get xp => _progress.xp;
  int get streakDays => _progress.streakDays;
  int get todayWordsReviewed => _progress.todayWordsReviewed;
  int get quizzesCompleted => _progress.quizzesCompleted;
  int get bestQuizPercent => _progress.bestQuizPercent;

  List<WordEntry> get allWords => VocabularyBank.entries;
  List<CommunicationScenario> get allScenarios => ScenarioBank.scenarios;

  WordEntry dailyWordFor(DateTime date) {
    final entries = VocabularyBank.entries;
    return entries[dayOrdinal(date).abs() % entries.length];
  }

  WordEntry get wordOfTheDay => dailyWordFor(_clock());

  List<(DateTime, WordEntry)> recentDailyWords({int count = 7}) {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    return List<(DateTime, WordEntry)>.generate(count, (index) {
      final date = today.subtract(Duration(days: count - 1 - index));
      return (date, dailyWordFor(date));
    });
  }

  CommunicationScenario get featuredScenario {
    final scenarios = ScenarioBank.scenarios;
    final incomplete = scenarios
        .where((s) => !_progress.completedScenarioIds.contains(s.id))
        .toList();
    if (incomplete.isNotEmpty) {
      return incomplete.first;
    }
    final index = dayOrdinal(_clock()).abs() % scenarios.length;
    return scenarios[index];
  }

  double get dailyGoalProgress {
    if (_progress.dailyGoalWords <= 0) return 0;
    return (_progress.todayWordsReviewed / _progress.dailyGoalWords).clamp(
      0.0,
      1.0,
    );
  }

  int get levelNumber => 1 + (_progress.xp ~/ 150);

  String get levelTitle {
    return switch (levelNumber) {
      1 => 'Curious Explorer',
      2 => 'Conversationalist',
      3 => 'Articulate Speaker',
      4 => 'Nuance Strategist',
      _ => 'Wordiva Fellow',
    };
  }

  int get xpIntoCurrentLevel => _progress.xp % 150;

  MasteryStatus masteryOf(String wordId) =>
      _progress.wordMastery[wordId] ?? MasteryStatus.unseen;

  bool isBookmarked(String wordId) =>
      _progress.bookmarkedWordIds.contains(wordId);

  List<String> get favoriteKeys =>
      _progress.bookmarkedWordIds.toList().reversed.toList();

  List<String> get searchHistory => List<String>.from(_progress.searchHistory);

  String favoriteKey(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final entry in VocabularyBank.entries) {
      if (entry.id == normalized || entry.word.toLowerCase() == normalized) {
        return entry.id;
      }
    }
    return normalized.replaceAll(RegExp(r'\s+'), '_');
  }

  bool isFavorite(String word) => isBookmarked(favoriteKey(word));

  Future<void> toggleFavorite(String word) => toggleBookmark(favoriteKey(word));

  bool isScenarioCompleted(String scenarioId) =>
      _progress.completedScenarioIds.contains(scenarioId);

  int get masteredCount => VocabularyBank.entries
      .where((w) => masteryOf(w.id) == MasteryStatus.mastered)
      .length;

  int get inProgressCount => VocabularyBank.entries.where((w) {
    final status = masteryOf(w.id);
    return status == MasteryStatus.learning || status == MasteryStatus.familiar;
  }).length;

  int get unseenCount => VocabularyBank.entries
      .where((w) => masteryOf(w.id) == MasteryStatus.unseen)
      .length;

  int get dueFlashcardCount => VocabularyBank.entries
      .where((w) => masteryOf(w.id) != MasteryStatus.mastered)
      .length;

  List<WordEntry> get dueFlashcards {
    final sorted = List<WordEntry>.from(VocabularyBank.entries);
    sorted.sort((a, b) {
      final tierCompare = masteryOf(a.id).tier.compareTo(masteryOf(b.id).tier);
      if (tierCompare != 0) return tierCompare;
      return a.word.compareTo(b.word);
    });
    return sorted;
  }

  List<WordEntry> get bookmarkedWords => VocabularyBank.entries
      .where((w) => _progress.bookmarkedWordIds.contains(w.id))
      .toList();

  List<WordEntry> get recentWords {
    final byId = {for (final w in VocabularyBank.entries) w.id: w};
    return _progress.recentWordIds
        .map((id) => byId[id])
        .whereType<WordEntry>()
        .toList();
  }

  List<WordEntry> wordsInCategory(WordCategory category) =>
      VocabularyBank.entries.where((w) => w.category == category).toList();

  int categoryWordCount(WordCategory category) =>
      wordsInCategory(category).length;

  int categoryMasteredCount(WordCategory category) =>
      wordsInCategory(category)
          .where((w) => masteryOf(w.id) == MasteryStatus.mastered)
          .length;

  double categoryCompletion(WordCategory category) {
    final inCategory = VocabularyBank.entries
        .where((w) => w.category == category)
        .toList();
    if (inCategory.isEmpty) return 0;
    final score = inCategory.fold<double>(0, (sum, entry) {
      return sum + (masteryOf(entry.id).tier / MasteryStatus.mastered.tier);
    });
    return (score / inCategory.length).clamp(0.0, 1.0);
  }

  WordEntry? findWordById(String id) {
    for (final entry in VocabularyBank.entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  Future<void> initialize() async {
    final todayKey = formatDateKey(_clock());
    var loaded = await _storage.load(todayKey);

    final yesterdayKey = previousDateKey(_clock());
    if (loaded.lastActiveDateKey != null &&
        loaded.lastActiveDateKey != todayKey &&
        loaded.lastActiveDateKey != yesterdayKey) {
      loaded = loaded.copyWith(streakDays: 0);
    }

    _progress = loaded;
    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleBookmark(String wordId) async {
    final nextBookmarks = Set<String>.from(_progress.bookmarkedWordIds);
    if (nextBookmarks.contains(wordId)) {
      nextBookmarks.remove(wordId);
    } else {
      nextBookmarks.add(wordId);
    }
    _progress = _progress.copyWith(bookmarkedWordIds: nextBookmarks);
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> reviewWord(String wordId, MasteryStatus newStatus) async {
    final previous = masteryOf(wordId);
    final nextMastery = Map<String, MasteryStatus>.from(_progress.wordMastery);
    nextMastery[wordId] = newStatus;

    final nextRecent = <String>[
      wordId,
      ..._progress.recentWordIds.where((id) => id != wordId),
    ].take(10).toList();

    final xpDelta = newStatus.tier > previous.tier
        ? newStatus.xpValue
        : (newStatus == MasteryStatus.mastered ? 10 : 8);

    _progress = _withActiveDayBump(_progress).copyWith(
      wordMastery: nextMastery,
      recentWordIds: nextRecent,
      todayWordsReviewed: _progress.todayWordsReviewed + 1,
      xp: _progress.xp + xpDelta,
    );
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> completeScenario(String scenarioId) async {
    final firstTime = !_progress.completedScenarioIds.contains(scenarioId);
    final nextCompleted = Set<String>.from(_progress.completedScenarioIds)
      ..add(scenarioId);

    _progress = _withActiveDayBump(_progress).copyWith(
      completedScenarioIds: nextCompleted,
      xp: _progress.xp + (firstTime ? 40 : 12),
    );
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> recordQuizResult({
    required int correctCount,
    required int totalCount,
  }) async {
    if (totalCount <= 0) return;
    final percent = ((correctCount / totalCount) * 100).round();
    final earnedXp = (correctCount * 15) + 10;

    _progress = _withActiveDayBump(_progress).copyWith(
      quizzesCompleted: _progress.quizzesCompleted + 1,
      bestQuizPercent: percent > _progress.bestQuizPercent
          ? percent
          : _progress.bestQuizPercent,
      todayWordsReviewed:
          _progress.todayWordsReviewed + (correctCount > 0 ? 1 : 0),
      xp: _progress.xp + earnedXp,
    );
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> recordSearch(String raw) async {
    final clean = raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty || clean.length > 48) return;
    final next = [
      clean,
      ..._progress.searchHistory.where((term) => term != clean),
    ].take(20).toList();
    if (next.length == _progress.searchHistory.length &&
        next.first == _progress.searchHistory.first) {
      return;
    }
    _progress = _progress.copyWith(searchHistory: next);
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> removeSearchHistory(String term) async {
    final clean = term.trim().toLowerCase();
    if (!_progress.searchHistory.contains(clean)) return;
    final next = _progress.searchHistory
        .where((item) => item != clean)
        .toList();
    _progress = _progress.copyWith(searchHistory: next);
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> clearSearchHistory() async {
    if (_progress.searchHistory.isEmpty) return;
    _progress = _progress.copyWith(searchHistory: const []);
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_progress.themeMode == mode) return;
    _progress = _progress.copyWith(themeMode: mode);
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> setDailyGoal(int goalWords) async {
    final clamped = goalWords.clamp(3, 15);
    _progress = _progress.copyWith(dailyGoalWords: clamped);
    notifyListeners();
    await _storage.save(_progress);
  }

  Future<void> resetProgress() async {
    await _storage.clear();
    final todayKey = formatDateKey(_clock());
    _progress = UserProgress.initial(todayKey)
        .copyWith(themeMode: _progress.themeMode);
    notifyListeners();
    await _storage.save(_progress);
  }

  UserProgress _withActiveDayBump(UserProgress source) {
    final now = _clock();
    final todayKey = formatDateKey(now);
    final yesterdayKey = previousDateKey(now);

    int nextStreak = source.streakDays;
    int nextTodayCount = source.todayWordsReviewed;
    if (source.todayDateKey != todayKey) {
      nextTodayCount = 0;
    }

    if (source.lastActiveDateKey != todayKey) {
      if (source.lastActiveDateKey == yesterdayKey) {
        nextStreak = source.streakDays + 1;
      } else {
        nextStreak = 1;
      }
    } else if (nextStreak == 0) {
      nextStreak = 1;
    }

    return source.copyWith(
      todayDateKey: todayKey,
      todayWordsReviewed: nextTodayCount,
      lastActiveDateKey: todayKey,
      streakDays: nextStreak,
    );
  }
}
