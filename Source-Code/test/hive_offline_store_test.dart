import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/hive_offline_store.dart';

class _OfflineHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    throw const SocketException('No network connection');
  }
}

const _entry = DictionaryEntry(
  word: 'lucidity',
  phonetic: '/luːˈsɪd.ə.ti/',
  phonetics: [
    DictionaryPhonetic(
      text: '/luːˈsɪd.ə.ti/',
      audio: 'https://example.com/lucidity.mp3',
    ),
  ],
  meanings: [
    DictionaryMeaning(
      partOfSpeech: 'noun',
      definitions: [
        DictionaryDefinition(
          definition: 'Clarity of expression or thought.',
          example: 'She spoke with lucidity.',
          synonyms: ['clarity'],
          antonyms: ['confusion'],
        ),
      ],
      synonyms: ['clarity'],
    ),
  ],
);

void main() {
  late Directory tempDir;
  late HiveOfflineStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wordiva_hive_');
    store = await HiveOfflineStore.open(directory: tempDir.path);
  });

  tearDown(() async {
    await store.close();
    Hive.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('Hive persists progress, favorites, theme, and search history', () async {
    final storage = store.progressStorage;
    var progress = await storage.load('2026-12-26');
    progress = progress.copyWith(
      themeMode: ThemeMode.dark,
      bookmarkedWordIds: {...progress.bookmarkedWordIds, 'lucidity'},
      searchHistory: ['lucidity', 'articulate'],
    );
    await storage.save(progress);

    final restored = await storage.load('2026-12-26');
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.bookmarkedWordIds, contains('lucidity'));
    expect(restored.searchHistory, ['lucidity', 'articulate']);

    await storage.clear();
    expect((await storage.load('2026-12-26')).searchHistory, isEmpty);
  });

  test('Hive falls back safely on corrupted progress JSON', () async {
    await Hive.box<String>(HiveOfflineStore.progressBoxName)
        .put(HiveOfflineStore.progressKey, '{not-valid-json');
    final restored = await store.progressStorage.load('2026-12-26');
    expect(restored.todayDateKey, '2026-12-26');
    expect(restored.bookmarkedWordIds, isNotEmpty);
  });

  test('DictionaryEntry JSON round-trips through Hive dictionary cache', () {
    final decoded = DictionaryEntry.fromJson(jsonDecode(jsonEncode(_entry.toJson())) as Map<String, dynamic>);
    expect(decoded.word, _entry.word);
    expect(decoded.displayPhonetic, _entry.displayPhonetic);
    expect(decoded.synonyms, _entry.synonyms);
    expect(decoded.antonyms, _entry.antonyms);
    expect(decoded.meanings.first.definitions.first.example, 'She spoke with lucidity.');
  });

  test('DictionaryApiService serves Hive-cached entries without network', () async {
    final cache = store.dictionaryCache;
    await cache.put('Lucidity', _entry);
    expect(cache.cachedWords, contains('lucidity'));

    final service = DictionaryApiService(
      client: _OfflineHttpClient(),
      offlineCache: cache,
    );
    addTearDown(service.dispose);

    final result = await service.lookup('  LUCIDITY  ');
    expect(result.isSuccess, isTrue);
    expect(result.fromOffline, isTrue);
    expect(result.entry?.word, 'lucidity');
  });
}
