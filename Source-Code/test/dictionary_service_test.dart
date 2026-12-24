import 'dart:convert';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/dictionary_service.dart';

void main() {
  group('DictionaryService', () {
    test(
      'looks up common, advanced, technical, and uncommon terms via API',
      () async {
        const words = [
          'hello',
          'obfuscate',
          'microarchitecture',
          'pulchritudinous',
        ];
        final client = MockClient((request) async {
          final word = request.url.pathSegments.last;
          expect(words, contains(word));
          return http.Response(
            jsonEncode([
              {
                'word': word,
                'meanings': [
                  {
                    'partOfSpeech': 'noun',
                    'definitions': [
                      {'definition': 'A definition for $word.'},
                    ],
                  },
                ],
              },
            ]),
            200,
          );
        });
        final service = DictionaryService(client: client);

        for (final word in words) {
          expect((await service.lookup(word)).word, word);
        }
        service.close();
      },
    );

    test(
      'looks up unrestricted words and parses pronunciation and meanings',
      () async {
        final client = MockClient((request) async {
          expect(request.url.host, 'api.dictionaryapi.dev');
          expect(
            request.url.pathSegments.last,
            'pneumonoultramicroscopicsilicovolcanoconiosis',
          );
          return http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'word': 'pneumonoultramicroscopicsilicovolcanoconiosis',
                  'phonetic': '/ˌnuː.mə.noʊˌʌl.trəˌmaɪ.krəˌskɑː.pɪkˌsɪl.ɪ.koʊˌvɑːl.kə.noʊˈkoʊ.niˈoʊ.sɪs/',
                  'phonetics': [
                    {
                      'text': '/ˌnuːmənoʊ/',
                      'audio': 'https://example.com/audio.mp3',
                    },
                  ],
                  'meanings': [
                    {
                      'partOfSpeech': 'noun',
                      'definitions': [
                        {
                          'definition': 'A lung disease caused by inhaling very fine silica dust.',
                          'example': 'The rare condition is associated with dust exposure.',
                          'synonyms': ['silicosis'],
                          'antonyms': [],
                        },
                      ],
                    },
                  ],
                },
              ]),
            ),
            200,
            headers: const {'content-type': 'application/json; charset=utf-8'},
          );
        });
        final service = DictionaryService(client: client);

        final entry = await service.lookup(
          'pneumonoultramicroscopicsilicovolcanoconiosis',
        );

        expect(entry.meanings.single.partOfSpeech, 'noun');
        expect(
          entry.meanings.single.definitions.single.example,
          contains('dust'),
        );
        expect(entry.synonyms, ['silicosis']);
        expect(entry.audioUrl, 'https://example.com/audio.mp3');
        service.close();
      },
    );

    test('combines all dictionary entries returned for a headword', () async {
      final service = DictionaryService(
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'word': 'conduct',
                  'phonetics': [
                    {
                      'text': '/ˈkɒndʌkt/',
                      'audio': 'https://example.com/noun.mp3',
                    },
                  ],
                  'meanings': [
                    {
                      'partOfSpeech': 'noun',
                      'definitions': [
                        {'definition': 'The manner in which a person behaves.'},
                      ],
                    },
                  ],
                },
                {
                  'word': 'conduct',
                  'phonetic': '/kənˈdʌkt/',
                  'meanings': [
                    {
                      'partOfSpeech': 'verb',
                      'definitions': [
                        {'definition': 'To organize and carry out.'},
                      ],
                    },
                  ],
                },
              ]),
            ),
            200,
            headers: const {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );

      final entry = await service.lookup('conduct');

      expect(entry.meanings.map((meaning) => meaning.partOfSpeech), [
        'noun',
        'verb',
      ]);
      expect(entry.phonetic, '/kənˈdʌkt/');
      expect(entry.audioUrl, 'https://example.com/noun.mp3');
      service.close();
    });

    test('reports an unknown word distinctly', () async {
      final service = DictionaryService(
        client: MockClient((_) async => http.Response('Not found', 404)),
      );

      await expectLater(
        service.lookup('word-that-does-not-exist-xyz'),
        throwsA(isA<WordNotFoundException>()),
      );
      service.close();
    });

    test('returns live spelling suggestions', () async {
      final service = DictionaryService(
        client: MockClient((request) async {
          expect(request.url.host, 'api.datamuse.com');
          expect(request.url.queryParameters['s'], 'accomodate');
          return http.Response(
            jsonEncode([
              {'word': 'accommodate'},
              {'word': 'accommodated'},
            ]),
            200,
          );
        }),
      );

      expect(await service.suggestions('accomodate'), [
        'accommodate',
        'accommodated',
      ]);
      service.close();
    });

    test('reports suggestion service failures clearly', () async {
      final service = DictionaryService(
        client: MockClient((_) async => http.Response('unavailable', 503)),
      );

      await expectLater(
        service.suggestions('wrod'),
        throwsA(isA<http.ClientException>()),
      );
      service.close();
    });
  });

  test('maps offline and timeout failures to useful messages', () {
    expect(
      networkErrorMessage(TimeoutException('timeout')),
      contains('too long'),
    );
    expect(
      networkErrorMessage(http.ClientException('offline')),
      contains('internet connection'),
    );
  });

  test('dictionary entries survive serialization with relations and audio', () {
    final entry = DictionaryEntry(
      word: 'bright',
      phonetic: '/braɪt/',
      phonetics: const [WordPhonetic(audio: 'https://example.com/bright.mp3')],
      meanings: const [
        WordMeaning(
          partOfSpeech: 'adjective',
          definitions: [
            WordDefinition(
              definition: 'Giving out or reflecting much light.',
              example: 'A bright room.',
              synonyms: ['shining'],
              antonyms: ['dim'],
            ),
          ],
        ),
      ],
    );

    final restored = DictionaryEntry.fromJson(entry.toJson());

    expect(restored.word, 'bright');
    expect(restored.phonetic, '/braɪt/');
    expect(
      restored.meanings.single.definitions.single.example,
      'A bright room.',
    );
    expect(restored.synonyms, ['shining']);
    expect(restored.antonyms, ['dim']);
    expect(restored.audioUrl, 'https://example.com/bright.mp3');
  });

  test('includes meaning-level synonyms and antonyms from the API', () {
    final entry = DictionaryEntry.fromJson({
      'word': 'bright',
      'meanings': [
        {
          'partOfSpeech': 'adjective',
          'synonyms': ['vivid'],
          'antonyms': ['dull'],
          'definitions': [
            {
              'definition': 'Giving out or reflecting much light.',
              'synonyms': ['shining'],
              'antonyms': ['dim'],
            },
          ],
        },
      ],
    });

    expect(entry.synonyms, ['vivid', 'shining']);
    expect(entry.antonyms, ['dull', 'dim']);
  });
}
