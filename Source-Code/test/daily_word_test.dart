import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/screens/today/daily_word_screen.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/state/wordiva_controller.dart';

class _FakeHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream.value(utf8.encode('[]')),
      404,
      headers: const {'content-type': 'application/json'},
    );
  }
}

void main() {
  test('daily word rotates deterministically by date', () async {
    final controller = WordivaController(
      storage: InMemoryProgressStorage(),
      clock: () => DateTime(2026, 12, 26),
    );
    await controller.initialize();

    final today = controller.wordOfTheDay;
    expect(controller.dailyWordFor(DateTime(2026, 12, 26)), today);
    expect(controller.dailyWordFor(DateTime(2026, 12, 27)).id, isNot(today.id));

    final archive = controller.recentDailyWords(count: 7);
    expect(archive.length, 7);
    expect(archive.last.$2.id, today.id);
    expect(archive.first.$1, DateTime(2026, 12, 20));
    expect(archive.map((e) => e.$2.id).toSet().length, 7);
  });

  testWidgets('DailyWordScreen renders daily word and archive', (tester) async {
    final controller = WordivaController(
      storage: InMemoryProgressStorage(),
      clock: () => DateTime(2026, 12, 26),
    );
    await controller.initialize();
    final dictionary = DictionaryApiService(client: _FakeHttpClient());
    addTearDown(dictionary.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: DailyWordScreen(
          controller: controller,
          dictionaryService: dictionary,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final word = controller.wordOfTheDay.word;
    expect(find.text('Daily Word'), findsOneWidget);
    expect(find.text('Today’s Word'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
    expect(word, isNotEmpty);
    expect(find.byTooltip('Previous day'), findsOneWidget);
    expect(find.byTooltip('Next day'), findsOneWidget);
    expect(find.text('Mark learned'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();
    expect(find.text('Today’s Word'), findsNothing);
    expect(find.text('Today'), findsOneWidget);
  });
}
