import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/app/wordiva_app.dart';
import 'package:wordiva/data/word_repository.dart';
import 'package:wordiva/models/user_progress.dart';
import 'package:wordiva/models/word_item.dart';
import 'package:wordiva/services/local_storage_service.dart';
import 'package:wordiva/state/app_controller.dart';

void main() {
  group('WordRepository', () {
    const repo = WordRepository();

    test('contains 36 words and 36 questions across 6 topics', () {
      expect(repo.words.length, 36);
      expect(repo.questions.length, 36);
      for (final topic in WordTopic.values) {
        expect(repo.wordsForTopic(topic).length, 6);
        expect(repo.questionsForTopic(topic).length, 6);
      }
    });

    test('dailyWordFor is deterministic for the same calendar date', () {
      final morning = repo.dailyWordFor(DateTime(2026, 12, 20, 8, 30));
      final evening = repo.dailyWordFor(DateTime(2026, 12, 20, 22, 15));
      expect(morning.id, evening.id);
    });

    test('filterWords matches search query, topic, and difficulty', () {
      final byQuery = repo.filterWords(query: 'clarify');
      expect(byQuery.map((w) => w.id), contains('w_clarify'));

      final byTopic = repo.filterWords(
        topic: WordTopic.travel,
        difficulty: WordDifficulty.beginner,
      );
      expect(byTopic, isNotEmpty);
      expect(byTopic.every((w) => w.topic == WordTopic.travel), isTrue);
      expect(byTopic.every((w) => w.difficulty == WordDifficulty.beginner), isTrue);
    });
  });

  group('AppController & Persistence', () {
    test('toggles saved and learned words and updates streak', () async {
      var now = DateTime(2026, 12, 20, 10);
      final controller = AppController(
        storage: InMemoryStorageService(),
        nowProvider: () => now,
      );

      await controller.toggleSaved('w_clarify');
      expect(controller.isSaved('w_clarify'), isTrue);

      await controller.toggleLearned('w_clarify');
      expect(controller.isLearned('w_clarify'), isTrue);
      expect(controller.streakDays, 1);
      expect(controller.learnedTodayCount, 1);

      now = DateTime(2026, 12, 21, 9);
      await controller.toggleLearned('w_considerate');
      expect(controller.streakDays, 2);
      expect(controller.learnedTodayCount, 1);

      await controller.resetProgress();
      expect(controller.progress.savedWordIds, isEmpty);
      expect(controller.progress.learnedWordIds, isEmpty);
      expect(controller.streakDays, 0);
    });

    test('SharedPreferencesStorageService round-trips progress JSON', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final storage = SharedPreferencesStorageService();
      final original = UserProgress(
        savedWordIds: <String>{'w_clarify', 'w_empathy'},
        learnedWordIds: <String>{'w_clarify'},
        streakDays: 4,
        lastStudiedDate: '2026-12-20',
        dailyGoal: 5,
        themeMode: ThemeMode.dark,
        quizAttempts: <QuizAttempt>[
          QuizAttempt(
            id: 'q1',
            topic: WordTopic.workplace,
            score: 5,
            total: 6,
            completedAt: DateTime(2026, 12, 20, 12),
          ),
        ],
      );

      await storage.saveProgress(original);
      final loaded = await storage.loadProgress();
      expect(loaded.savedWordIds, original.savedWordIds);
      expect(loaded.learnedWordIds, original.learnedWordIds);
      expect(loaded.streakDays, 4);
      expect(loaded.dailyGoal, 5);
      expect(loaded.themeMode, ThemeMode.dark);
      expect(loaded.quizAttempts.length, 1);
      expect(loaded.quizAttempts.first.score, 5);
    });
  });

  group('WordivaApp widgets', () {
    testWidgets('renders Today screen, navigates tabs, searches, and saves', (tester) async {
      final controller = AppController(
        storage: InMemoryStorageService(),
        nowProvider: () => DateTime(2026, 12, 20, 10),
      );
      final todayWord = controller.todayWord;

      await tester.pumpWidget(WordivaApp(controller: controller));
      await tester.pumpAndSettle();

      // Today dashboard displays the daily word.
      expect(find.text('WORD OF THE DAY'), findsOneWidget);
      expect(find.text(todayWord.word), findsWidgets);

      // Navigate to Explore and search.
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Empathy');
      await tester.pumpAndSettle();
      final empathyTile = find.widgetWithText(ListTile, 'Empathy');
      expect(empathyTile, findsOneWidget);

      // Open Word Detail and bookmark it.
      await tester.tap(empathyTile);
      await tester.pumpAndSettle();
      expect(find.text('Everyday tip'), findsOneWidget);
      await tester.tap(find.byTooltip('Save word'));
      await tester.pumpAndSettle();
      expect(controller.isSaved('w_empathy'), isTrue);

      // Return and check Saved tab.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Empathy'), findsOneWidget);

      // Switch to Practice tab and launch a quiz.
      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start').first);
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 6'), findsOneWidget);
    });

    testWidgets('Settings toggles dark theme mode', (tester) async {
      final controller = AppController(storage: InMemoryStorageService());

      await tester.pumpWidget(WordivaApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(controller.themeMode, ThemeMode.dark);
    });
  });
}
