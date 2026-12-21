import 'package:material_ui/material_ui.dart';

import 'word_item.dart';

/// Record of a completed topic practice quiz.
class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.topic,
    required this.score,
    required this.total,
    required this.completedAt,
  });

  final String id;
  final WordTopic topic;
  final int score;
  final int total;
  final DateTime completedAt;

  double get accuracy => total == 0 ? 0 : score / total;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'topic': topic.name,
        'score': score,
        'total': total,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    final topicName = json['topic'] as String? ?? WordTopic.everydayConversation.name;
    final topic = WordTopic.values.firstWhere(
      (t) => t.name == topicName,
      orElse: () => WordTopic.everydayConversation,
    );
    return QuizAttempt(
      id: json['id'] as String? ?? '',
      topic: topic,
      score: json['score'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// Offline learner progress persisted locally.
class UserProgress {
  const UserProgress({
    this.savedWordIds = const <String>{},
    this.learnedWordIds = const <String>{},
    this.streakDays = 0,
    this.lastStudiedDate,
    this.dailyGoal = 3,
    this.themeMode = ThemeMode.system,
    this.quizAttempts = const <QuizAttempt>[],
    this.learnedTodayDate,
    this.learnedTodayCount = 0,
  });

  final Set<String> savedWordIds;
  final Set<String> learnedWordIds;
  final int streakDays;
  final String? lastStudiedDate;
  final int dailyGoal;
  final ThemeMode themeMode;
  final List<QuizAttempt> quizAttempts;
  final String? learnedTodayDate;
  final int learnedTodayCount;

  UserProgress copyWith({
    Set<String>? savedWordIds,
    Set<String>? learnedWordIds,
    int? streakDays,
    String? lastStudiedDate,
    bool clearLastStudiedDate = false,
    int? dailyGoal,
    ThemeMode? themeMode,
    List<QuizAttempt>? quizAttempts,
    String? learnedTodayDate,
    bool clearLearnedTodayDate = false,
    int? learnedTodayCount,
  }) {
    return UserProgress(
      savedWordIds: savedWordIds ?? this.savedWordIds,
      learnedWordIds: learnedWordIds ?? this.learnedWordIds,
      streakDays: streakDays ?? this.streakDays,
      lastStudiedDate: clearLastStudiedDate ? null : (lastStudiedDate ?? this.lastStudiedDate),
      dailyGoal: dailyGoal ?? this.dailyGoal,
      themeMode: themeMode ?? this.themeMode,
      quizAttempts: quizAttempts ?? this.quizAttempts,
      learnedTodayDate: clearLearnedTodayDate ? null : (learnedTodayDate ?? this.learnedTodayDate),
      learnedTodayCount: learnedTodayCount ?? this.learnedTodayCount,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'savedWordIds': savedWordIds.toList(),
        'learnedWordIds': learnedWordIds.toList(),
        'streakDays': streakDays,
        'lastStudiedDate': lastStudiedDate,
        'dailyGoal': dailyGoal,
        'themeMode': themeMode.name,
        'quizAttempts': quizAttempts.map((a) => a.toJson()).toList(),
        'learnedTodayDate': learnedTodayDate,
        'learnedTodayCount': learnedTodayCount,
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String? ?? ThemeMode.system.name;
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    final rawAttempts = json['quizAttempts'] as List<dynamic>? ?? const <dynamic>[];
    return UserProgress(
      savedWordIds: (json['savedWordIds'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toSet(),
      learnedWordIds: (json['learnedWordIds'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toSet(),
      streakDays: json['streakDays'] as int? ?? 0,
      lastStudiedDate: json['lastStudiedDate'] as String?,
      dailyGoal: (json['dailyGoal'] as int? ?? 3).clamp(1, 10),
      themeMode: themeMode,
      quizAttempts: rawAttempts
          .whereType<Map<String, dynamic>>()
          .map(QuizAttempt.fromJson)
          .toList(),
      learnedTodayDate: json['learnedTodayDate'] as String?,
      learnedTodayCount: json['learnedTodayCount'] as int? ?? 0,
    );
  }
}
