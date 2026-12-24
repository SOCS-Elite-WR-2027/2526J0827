import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/screens/quiz_screen.dart';
import 'package:wordiva/services/progress_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('keeps answers when navigating and saves the final quiz score', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: QuizScreen())),
    );
    await tester.pumpAndSettle();

    var correctCount = 0;
    for (var question = 0; question < 8; question++) {
      await _scrollAndTap(tester, find.byKey(const ValueKey('quiz-option-0')));
      if (find.text('Correct! Great work.').evaluate().isNotEmpty) {
        correctCount++;
      } else {
        expect(
          find.textContaining('Not quite. Correct answer:'),
          findsOneWidget,
        );
      }
      final action = question == 7 ? 'Finish' : 'Next';
      await _scrollAndTap(tester, find.text(action));
      if (question == 0) {
        await _scrollAndTap(tester, find.text('Previous'));
        expect(
          correctCount == 1
              ? find.text('Correct! Great work.')
              : find.textContaining('Not quite. Correct answer:'),
          findsOneWidget,
        );
        await _scrollAndTap(tester, find.text('Next'));
      }
    }

    expect(find.text('Quiz Complete'), findsOneWidget);
    expect(
      find.text(
        '$correctCount / 8 correct (${(correctCount / 8 * 100).round()}%)',
      ),
      findsOneWidget,
    );
    final progress = await ProgressStorage().load();
    expect(progress['score'], correctCount);
    expect(progress['total'], 8);
    expect(progress['practice'], 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports topic practice and mode switching', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final topic = ValueNotifier<String?>('Technology');
    addTearDown(topic.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: QuizScreen(topicNotifier: topic))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Topic: Technology'), findsOneWidget);
    await _scrollAndTap(tester, find.text('Practice'));
    expect(find.text('Question 1 of 8'), findsOneWidget);

    await _scrollAndTap(tester, find.byIcon(Icons.clear));
    expect(find.text('Topic: Technology'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, 1200),
    );
    await tester.pumpAndSettle();
  }
  await tester.scrollUntilVisible(
    finder,
    600,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
