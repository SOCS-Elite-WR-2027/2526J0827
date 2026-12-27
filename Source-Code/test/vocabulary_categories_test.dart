import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/screens/vocabulary/categories_view.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/state/wordiva_controller.dart';

void main() {
  test('category counts cover the full lexicon', () async {
    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    final total = WordCategory.values.fold<int>(
      0,
      (sum, category) => sum + controller.categoryWordCount(category),
    );
    expect(total, controller.allWords.length);
    for (final category in WordCategory.values) {
      expect(controller.wordsInCategory(category), isNotEmpty);
      expect(
        controller.categoryCompletion(category),
        inInclusiveRange(0.0, 1.0),
      );
    }
  });

  testWidgets('CategoriesView opens a category study screen', (tester) async {
    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoriesView(
            controller: controller,
            onOpenCategory: (category) {
              Navigator.of(tester.element(find.byType(CategoriesView))).push(
                MaterialPageRoute<void>(
                  builder: (_) => CategoryStudyScreen(
                    controller: controller,
                    category: category,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learning Categories'), findsOneWidget);
    for (final category in WordCategory.values) {
      expect(find.text(category.label), findsOneWidget);
    }

    await tester.tap(find.text(WordCategory.workplace.label));
    await tester.pumpAndSettle();

    expect(find.text('Practice this category'), findsOneWidget);
    expect(
      find.text('Words in ${WordCategory.workplace.label}'),
      findsOneWidget,
    );
  });
}
