import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/word_entry.dart';

/// Persisted learner state across vocabulary mastery, scenarios, and preferences.
class UserProgress {
  const UserProgress({
    required this.themeMode,
    required this.dailyGoalWords,
    required this.xp,
    required this.streakDays,
    required this.lastActiveDateKey,
    required this.todayDateKey,
    required this.todayWordsReviewed,
    required this.wordMastery,
    required this.bookmarkedWordIds,
    required this.completedScenarioIds,
    required this.recentWordIds,
    required this.searchHistory,
    required this.quizzesCompleted,
    required this.bestQuizPercent,
  });

  factory UserProgress.initial(String todayDateKey) {
    return UserProgress(
      themeMode: ThemeMode.system,
      dailyGoalWords: 5,
      xp: 40,
      streakDays: 1,
      lastActiveDateKey: todayDateKey,
      todayDateKey: todayDateKey,
      todayWordsReviewed: 0,
      wordMastery: const {
        'articulate': MasteryStatus.learning,
        'rapport': MasteryStatus.familiar,
        'pragmatic': MasteryStatus.mastered,
      },
      bookmarkedWordIds: const {'articulate', 'nuanced'},
      completedScenarioIds: const {},
      recentWordIds: const ['articulate', 'rapport', 'pragmatic'],
      searchHistory: const [],
      quizzesCompleted: 0,
      bestQuizPercent: 0,
    );
  }

  factory UserProgress.fromJson(
    Map<String, dynamic> json,
    String currentTodayKey,
  ) {
    final storedTodayKey = json['todayDateKey'] as String?;
    final sameDay = storedTodayKey == currentTodayKey;

    final rawMastery = json['wordMastery'];
    final masteryMap = <String, MasteryStatus>{};
    if (rawMastery is Map) {
      for (final entry in rawMastery.entries) {
        masteryMap[entry.key.toString()] =
            MasteryStatus.fromName(entry.value?.toString());
      }
    }

    final rawBookmarks = json['bookmarkedWordIds'];
    final bookmarks = <String>{};
    if (rawBookmarks is List) {
      for (final item in rawBookmarks) {
        bookmarks.add(item.toString());
      }
    }

    final rawScenarios = json['completedScenarioIds'];
    final scenarios = <String>{};
    if (rawScenarios is List) {
      for (final item in rawScenarios) {
        scenarios.add(item.toString());
      }
    }

    final rawRecent = json['recentWordIds'];
    final recent = <String>[];
    if (rawRecent is List) {
      for (final item in rawRecent) {
        recent.add(item.toString());
      }
    }

    final rawSearchHistory = json['searchHistory'];
    final searchHistory = <String>[];
    if (rawSearchHistory is List) {
      for (final item in rawSearchHistory) {
        final term = item.toString().trim().toLowerCase();
        if (term.isNotEmpty && !searchHistory.contains(term)) {
          searchHistory.add(term);
        }
        if (searchHistory.length >= 20) break;
      }
    }

    return UserProgress(
      themeMode: _parseThemeMode(json['themeMode'] as String?),
      dailyGoalWords: (json['dailyGoalWords'] as num?)?.toInt().clamp(3, 15) ?? 5,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 1,
      lastActiveDateKey: json['lastActiveDateKey'] as String?,
      todayDateKey: currentTodayKey,
      todayWordsReviewed:
          sameDay ? ((json['todayWordsReviewed'] as num?)?.toInt() ?? 0) : 0,
      wordMastery: masteryMap,
      bookmarkedWordIds: bookmarks,
      completedScenarioIds: scenarios,
      recentWordIds: recent,
      searchHistory: searchHistory,
      quizzesCompleted: (json['quizzesCompleted'] as num?)?.toInt() ?? 0,
      bestQuizPercent: (json['bestQuizPercent'] as num?)?.toInt() ?? 0,
    );
  }

  final ThemeMode themeMode;
  final int dailyGoalWords;
  final int xp;
  final int streakDays;
  final String? lastActiveDateKey;
  final String todayDateKey;
  final int todayWordsReviewed;
  final Map<String, MasteryStatus> wordMastery;
  final Set<String> bookmarkedWordIds;
  final Set<String> completedScenarioIds;
  final List<String> recentWordIds;
  final List<String> searchHistory;
  final int quizzesCompleted;
  final int bestQuizPercent;

  UserProgress copyWith({
    ThemeMode? themeMode,
    int? dailyGoalWords,
    int? xp,
    int? streakDays,
    String? lastActiveDateKey,
    String? todayDateKey,
    int? todayWordsReviewed,
    Map<String, MasteryStatus>? wordMastery,
    Set<String>? bookmarkedWordIds,
    Set<String>? completedScenarioIds,
    List<String>? recentWordIds,
    List<String>? searchHistory,
    int? quizzesCompleted,
    int? bestQuizPercent,
  }) {
    return UserProgress(
      themeMode: themeMode ?? this.themeMode,
      dailyGoalWords: dailyGoalWords ?? this.dailyGoalWords,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDateKey: lastActiveDateKey ?? this.lastActiveDateKey,
      todayDateKey: todayDateKey ?? this.todayDateKey,
      todayWordsReviewed: todayWordsReviewed ?? this.todayWordsReviewed,
      wordMastery: wordMastery ?? this.wordMastery,
      bookmarkedWordIds: bookmarkedWordIds ?? this.bookmarkedWordIds,
      completedScenarioIds: completedScenarioIds ?? this.completedScenarioIds,
      recentWordIds: recentWordIds ?? this.recentWordIds,
      searchHistory: searchHistory ?? this.searchHistory,
      quizzesCompleted: quizzesCompleted ?? this.quizzesCompleted,
      bestQuizPercent: bestQuizPercent ?? this.bestQuizPercent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'dailyGoalWords': dailyGoalWords,
      'xp': xp,
      'streakDays': streakDays,
      'lastActiveDateKey': lastActiveDateKey,
      'todayDateKey': todayDateKey,
      'todayWordsReviewed': todayWordsReviewed,
      'wordMastery': wordMastery.map((key, value) => MapEntry(key, value.name)),
      'bookmarkedWordIds': bookmarkedWordIds.toList(),
      'completedScenarioIds': completedScenarioIds.toList(),
      'recentWordIds': recentWordIds,
      'searchHistory': searchHistory,
      'quizzesCompleted': quizzesCompleted,
      'bestQuizPercent': bestQuizPercent,
    };
  }

  static ThemeMode _parseThemeMode(String? raw) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }
}
