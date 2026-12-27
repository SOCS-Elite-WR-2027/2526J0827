import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/data/quiz_generator.dart';
import 'package:wordiva/models/quiz_question.dart';
import 'package:wordiva/screens/practice/quiz_session_screen.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/state/wordiva_controller.dart';

void main() {
  test('challenge8 generates 8 unique, valid mixed questions', () {
    final questions = QuizGenerator.generate(QuizMode.challenge8, seed: 19);
    expect(questions.length, 8);
    expect(questions.map((q) => q.id).toSet().length, 8);
    expect(QuizMode.challenge8.defaultQuestionCount, 8);

    final modes = questions.map((q) => q.mode).toSet();
    expect(modes.length, greaterThanOrEqualTo(2));

    for (final question in questions) {
      expect(question.options.length, 4);
      expect(question.options.toSet().length, 4);
      expect(question.correctIndex, greaterThanOrEqualTo(0));
      expect(question.correctIndex, lessThanOrEqualTo(3));
      expect(question.explanation, isNotEmpty);
    }
  });

  testWidgets('8-question quiz runs interactively and shows review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: QuizSessionScreen(
          controller: controller,
          mode: QuizMode.challenge8,
          seed: 19,
        ),
      ),
    );

    final questions = QuizGenerator.generate(QuizMode.challenge8, seed: 19);
    expect(find.text('Question 1 of 8'), findsOneWidget);

    for (var i = 0; i < 8; i++) {
      expect(find.text('Question ${i + 1} of 8'), findsOneWidget);
      final optionText = questions[i].options[questions[i].correctIndex];
      await tester.tap(find.text(optionText).first);
      await tester.pumpAndSettle();
      final nextLabel = i == 7 ? 'See Results' : 'Next Question';
      await tester.tap(find.text(nextLabel));
      await tester.pumpAndSettle();
    }

    expect(
      find.textContaining('You answered 8 out of 8 correctly'),
      findsWidgets,
    );
    expect(find.text('Review answers'), findsOneWidget);
    expect(find.textContaining('Q1 ·'), findsOneWidget);
    expect(controller.quizzesCompleted, 1);
    expect(controller.bestQuizPercent, 100);
  });

  testWidgets('Next Question resets the quiz scroll position', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: QuizSessionScreen(
          controller: controller,
          mode: QuizMode.challenge8,
          seed: 19,
        ),
      ),
    );

    final questions = QuizGenerator.generate(QuizMode.challenge8, seed: 19);
    await tester.scrollUntilVisible(
      find.text(questions.first.options.first),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(questions.first.options.first));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Next Question'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      greaterThan(0),
    );
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 8'), findsOneWidget);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      0,
    );
  });
}
