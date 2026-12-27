import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/widgets/live_dictionary_card.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  handler;
  int callCount = 0;
  Uri? lastUri;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    callCount++;
    lastUri = request.url;
    return handler(request);
  }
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
    'word': 'serendipity',
    'phonetic': '/ˌser.ənˈdɪp.ə.ti/',
    'phonetics': [
      {
        'text': '/ˌser.ənˈdɪp.ə.ti/',
        'audio': 'https://api.dictionaryapi.dev/media/pronunciations/en/serendipity-us.mp3',
      },
    ],
    'meanings': [
      {
        'partOfSpeech': 'noun',
        'definitions': [
          {
            'definition':
                'The occurrence of finding something valuable by chance.',
            'example': 'Their meeting was pure serendipity.',
            'synonyms': ['chance', 'luck'],
            'antonyms': ['misfortune'],
          },
        ],
        'synonyms': ['chance'],
      },
    ],
    'sourceUrls': ['https://en.wiktionary.org/wiki/serendipity'],
  },
];

void main() {
  test('DictionaryApiService parses entries and caches results', () async {
    final client = _FakeHttpClient(
      (_) async => _jsonResponse(200, _sampleResponse),
    );
    final service = DictionaryApiService(client: client);
    addTearDown(service.dispose);

    final result = await service.lookup('  Serendipity ');
    expect(result.status, DictionaryLookupStatus.success);
    expect(result.isSuccess, isTrue);
    expect(client.callCount, 1);
    expect(
      client.lastUri?.toString(),
      'https://api.dictionaryapi.dev/api/v2/entries/en/serendipity',
    );

    final entry = result.entry!;
    expect(entry.word, 'serendipity');
    expect(entry.displayPhonetic, '/ˌser.ənˈdɪp.ə.ti/');
    expect(entry.audioUrl, contains('serendipity-us.mp3'));
    expect(entry.meanings.single.partOfSpeech, 'noun');
    expect(
      entry.meanings.single.definitions.single.example,
      'Their meeting was pure serendipity.',
    );
    expect(entry.synonyms, contains('chance'));
    expect(entry.antonyms, contains('misfortune'));

    final cached = await service.lookup('serendipity');
    expect(cached.isSuccess, isTrue);
    expect(client.callCount, 1);
  });

  test('DictionaryApiService handles 404 not found', () async {
    final client = _FakeHttpClient(
      (_) async => _jsonResponse(404, {'title': 'No Definitions Found'}),
    );
    final service = DictionaryApiService(client: client);
    addTearDown(service.dispose);

    final result = await service.lookup('notarealwordxyz');
    expect(result.status, DictionaryLookupStatus.notFound);
    expect(result.entry, isNull);
    expect(result.message, contains('notarealwordxyz'));
  });

  test('DictionaryApiService handles network failure', () async {
    final client = _FakeHttpClient(
      (_) async => throw const SocketException('offline'),
    );
    final service = DictionaryApiService(client: client);
    addTearDown(service.dispose);

    final result = await service.lookup('nuance');
    expect(result.status, DictionaryLookupStatus.error);
    expect(result.message, contains('offline'));
  });

  test('DictionaryApiService handles unexpected payloads', () async {
    final client = _FakeHttpClient(
      (_) async => _jsonResponse(200, {'bad': true}),
    );
    final service = DictionaryApiService(client: client);
    addTearDown(service.dispose);

    final result = await service.lookup('nuance');
    expect(result.status, DictionaryLookupStatus.error);
  });

  testWidgets('LiveDictionaryCard renders API definitions', (tester) async {
    final client = _FakeHttpClient(
      (_) async => _jsonResponse(200, _sampleResponse),
    );
    final service = DictionaryApiService(client: client);
    addTearDown(service.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LiveDictionaryCard(word: 'serendipity', service: service),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Live Dictionary'), findsOneWidget);
    expect(
      find.text('The occurrence of finding something valuable by chance.'),
      findsOneWidget,
    );
    expect(
      find.text('“Their meeting was pure serendipity.”'),
      findsOneWidget,
    );
    expect(find.text('noun'), findsOneWidget);
    expect(find.text('Phonetics & Pronunciation'), findsOneWidget);
    expect(find.text('/ˌser.ənˈdɪp.ə.ti/'), findsOneWidget);
    expect(find.text('Synonyms'), findsOneWidget);
    expect(find.text('Antonyms'), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);
  });

  test('DictionaryDefinition parses string synonyms safely', () {
    final meaning = DictionaryMeaning.fromJson(const {
      'partOfSpeech': 'noun',
      'definitions': [
        {'definition': 'A test', 'synonyms': 'alpha beta'},
      ],
    });
    expect(meaning.definitions.single.synonyms, ['alpha', 'beta']);
  });
}
