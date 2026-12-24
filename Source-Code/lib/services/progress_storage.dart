import 'package:shared_preferences/shared_preferences.dart';

class ProgressStorage {
  static const _quizScoreKey = 'wordiva_quiz_score_v1';
  static const _quizTotalKey = 'wordiva_quiz_total_v1';
  static const _practiceCountKey = 'wordiva_practice_count_v1';

  Future<Map<String, int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'score': prefs.getInt(_quizScoreKey) ?? 0,
      'total': prefs.getInt(_quizTotalKey) ?? 0,
      'practice': prefs.getInt(_practiceCountKey) ?? 0,
    };
  }

  Future<void> recordQuiz({required int score, required int total}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_quizScoreKey, (prefs.getInt(_quizScoreKey) ?? 0) + score);
    await prefs.setInt(_quizTotalKey, (prefs.getInt(_quizTotalKey) ?? 0) + total);
    await prefs.setInt(_practiceCountKey, (prefs.getInt(_practiceCountKey) ?? 0) + 1);
  }
}

