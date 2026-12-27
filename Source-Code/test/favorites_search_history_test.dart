import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/user_progress.dart';
import 'package:wordiva/screens/vocabulary/dictionary_lookup_view.dart';
import 'package:wordiva/screens/vocabulary/favorites_view.dart';
import 'package:wordiva/screens/vocabulary/search_history_view.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/state/wordiva_controller.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}

http.StreamedResponse _jsonResponse(int status, Object body) {
  return http.StreamedResponse(
    Stream.value(utf8.encode(jsonEncode(body))),
    status,
    headers: const {'content-type': 'application/json'},
  );
}

const _sampleResponse = [
  {
    'word': 'lucidity',
    'phonetic': '/luːˈsɪd.ə.ti/',
    'phonetics': [
      {
        'text': '/luːˈsɪd.ə.ti/',
        'audio': 'https://api.dictionaryapi.dev/media/pronunciations/en/lucidity-us.mp3',
      },
    ],
    'meanings': [
      {
        'partOfSpeech': 'noun',
        'definitions': [
          {
            'definition': 'Clarity of expression or thought.',
            'example': 'She spoke with remarkable lucidity.',
          },
        ],
        'synonyms': ['clarity'],
      },
    ],
  },
];

WordivaController _controller([ProgressStorage? storage]) =>
    WordivaController(storage: storage ?? InMemoryProgressStorage());

void main() {
  test('search history dedupes, caps, removes, clears, and persists', () async {
    final storage = InMemoryProgressStorage();
    final controller = _controller(storage);
    await controller.initialize();

    for (var i = 0; i < 22; i++) {
      await controller.recordSearch('  Word$i  ');
    }
    await controller.recordSearch('word0');
    expect(controller.searchHistory.first, 'word0');
    expect(controller.searchHistory.length, 20);

    final restored = await storage.load('2026-12-26');
    expect(restored.searchHistory, controller.searchHistory);
    expect(
      UserProgress.fromJson(restored.toJson(), '2026-12-26').searchHistory,
      controller.searchHistory,
    );

    await controller.removeSearchHistory('word0');
    expect(controller.searchHistory, isNot(contains('word0')));
    await controller.clearSearchHistory();
    expect(controller.searchHistory, isEmpty);
  });

  test('favorites support curated ids and live dictionary words', () async {
    final controller = _controller();
    await controller.initialize();

    expect(controller.favoriteKey('read the room'), 'read_the_room');
    expect(controller.isFavorite('articulate'), isTrue);
    expect(controller.isFavorite('Read the Room'), isFalse);

    await controller.toggleFavorite('Lucidity');
    expect(controller.isFavorite('lucidity'), isTrue);
    expect(controller.favoriteKeys.first, 'lucidity');
    await controller.toggleFavorite('lucidity');
    expect(controller.isFavorite('lucidity'), isFalse);
  });

  testWidgets('DictionaryLookupView records searches and shows history', (
    tester,
  ) async {
    final controller = _controller();
    await controller.initialize();
    final service = DictionaryApiService(
      client: _FakeHttpClient((_) async => _jsonResponse(200, _sampleResponse)),
    );
    addTearDown(service.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DictionaryLookupView(
            controller: controller,
            service: service,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'lucidity');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Recent searches'), findsOneWidget);
    expect(find.text('lucidity').first, findsWidgets);
    expect(controller.searchHistory, ['lucidity']);
    await tester.scrollUntilVisible(
      find.byTooltip('Add favorite'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byTooltip('Add favorite'), findsOneWidget);

    await tester.tap(find.byTooltip('Add favorite'));
    await tester.pumpAndSettle();
    expect(controller.isFavorite('lucidity'), isTrue);

    await tester.scrollUntilVisible(
      find.text('Clear'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(controller.searchHistory, isEmpty);
  });

  testWidgets('FavoritesView filters and removes favorites', (tester) async {
    final controller = _controller();
    await controller.initialize();
    final service = DictionaryApiService(
      client: _FakeHttpClient((_) async => _jsonResponse(200, _sampleResponse)),
    );
    addTearDown(service.dispose);
    await service.lookup('lucidity');
    await controller.toggleFavorite('lucidity');

    String? openedTerm;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FavoritesView(
            controller: controller,
            service: service,
            onOpenLookup: (term) => openedTerm = term,
          ),
        ),
      ),
    );

    expect(find.text('lucidity'), findsOneWidget);
    expect(find.text('articulate'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'lucid');
    await tester.pumpAndSettle();
    expect(find.text('lucidity'), findsOneWidget);
    expect(find.text('articulate'), findsNothing);

    await tester.tap(find.byTooltip('Remove favorite').first);
    await tester.pumpAndSettle();
    expect(controller.isFavorite('lucidity'), isFalse);
    expect(openedTerm, isNull);
  });

  testWidgets('SearchHistoryView replays and removes history', (tester) async {
    final controller = _controller();
    await controller.initialize();
    await controller.recordSearch('lucidity');
    await controller.recordSearch('articulate');

    String? openedTerm;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchHistoryView(
            controller: controller,
            onOpenLookup: (term) => openedTerm = term,
          ),
        ),
      ),
    );

    expect(find.text('articulate'), findsOneWidget);
    await tester.tap(find.text('lucidity'));
    await tester.pumpAndSettle();
    expect(openedTerm, 'lucidity');

    await tester.tap(find.byTooltip('Remove "lucidity"'));
    await tester.pumpAndSettle();
    expect(controller.searchHistory, ['articulate']);

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(controller.searchHistory, isEmpty);
    expect(find.text('No search history yet'), findsOneWidget);
  });
}
