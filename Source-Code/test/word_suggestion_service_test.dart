import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/screens/vocabulary/dictionary_lookup_view.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/word_suggestion_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/services/progress_storage.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  handler;
  final List<Uri> uris = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    uris.add(request.url);
    return handler(request);
  }
}

http.StreamedResponse _jsonResponse(Object body) {
  return http.StreamedResponse(
    Stream.value(utf8.encode(jsonEncode(body))),
    200,
    headers: const {'content-type': 'application/json'},
  );
}

void main() {
  test('WordSuggestionService fetches prefix suggestions', () async {
    final client = _FakeHttpClient((request) async {
      if (request.url.path == '/sug') {
        return _jsonResponse([
          {'word': 'serendipity', 'score': 300000},
          {'word': 'serendipitous', 'score': 290000},
          {'word': 'serendipity berry', 'score': 100},
        ]);
      }
      return _jsonResponse([]);
    });
    final service = WordSuggestionService(client: client);
    addTearDown(service.dispose);

    final suggestions = await service.suggestionsForPrefix('serendip');
    expect(suggestions.map((s) => s.word), ['serendipity', 'serendipitous']);
    expect(client.uris.single.path, '/sug');
    expect(client.uris.single.queryParameters['s'], 'serendip');

    final cached = await service.suggestionsForPrefix('serendip');
    expect(cached.length, 2);
    expect(client.uris.length, 1);
  });

  test('WordSuggestionService suggests spelling corrections', () async {
    final client = _FakeHttpClient((request) async {
      if (request.url.path == '/words') {
        return _jsonResponse([
          {'word': 'serendipity', 'score': 175074},
          {'word': 'serenity', 'score': 80030},
        ]);
      }
      return _jsonResponse([]);
    });
    final service = WordSuggestionService(client: client);
    addTearDown(service.dispose);

    final corrections = await service.spellingCorrections('serendipty');
    expect(corrections.first.word, 'serendipity');
    expect(client.uris.single.path, '/words');
    expect(client.uris.single.queryParameters['sp'], 'serendipty');
  });

  test('WordSuggestionService falls back to local lexicon offline', () async {
    final client = _FakeHttpClient((_) async {
      throw const SocketException('offline');
    });
    final dictionary = DictionaryApiService(client: client);
    final service = WordSuggestionService(
      client: client,
      dictionaryService: dictionary,
    );
    addTearDown(() {
      service.dispose();
      dictionary.dispose();
    });

    final corrections = await service.spellingCorrections('nuancd');
    expect(corrections.map((s) => s.word).contains('nuanced'), isTrue);
  });

  testWidgets('DictionaryLookupView shows suggestions and did-you-mean', (
    tester,
  ) async {
    final client = _FakeHttpClient((request) async {
      if (request.url.path == '/sug') {
        return _jsonResponse([
          {'word': 'nuance', 'score': 100},
        ]);
      }
      if (request.url.path == '/words') {
        return _jsonResponse([
          {'word': 'nuance', 'score': 100},
        ]);
      }
      return _jsonResponse({'title': 'No Definitions Found'});
    });
    final dictionary = DictionaryApiService(
      client: client,
      baseUrl: 'https://api.dictionaryapi.dev/api/v2/entries/en',
    );
    final suggestions = WordSuggestionService(
      client: client,
      dictionaryService: dictionary,
    );
    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();
    addTearDown(() {
      suggestions.dispose();
      dictionary.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DictionaryLookupView(
            controller: controller,
            service: dictionary,
            suggestionService: suggestions,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'nuan');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Word suggestions'), findsOneWidget);
    expect(find.text('nuance'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'nuanc');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Did you mean?'), findsOneWidget);
  });
}
