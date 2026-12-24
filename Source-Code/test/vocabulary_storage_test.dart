import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/vocabulary_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('keeps recent searches unique and bounded', () async {
    final storage = VocabularyStorage();
    for (var index = 0; index < 22; index++) {
      await storage.addHistory('word$index');
    }
    await storage.addHistory('WORD21');

    final history = await storage.loadHistory();

    expect(history, hasLength(20));
    expect(history.first, 'WORD21');
    expect(history, isNot(contains('word0')));
  });

  test('stores complete favorite words and dictionary cache offline', () async {
    final storage = VocabularyStorage();
    const entry = DictionaryEntry(
      word: 'eloquent',
      phonetic: '/ˈel.ə.kwənt/',
      meanings: [
        WordMeaning(
          partOfSpeech: 'adjective',
          definitions: [
            WordDefinition(
              definition: 'Fluent or persuasive in speaking or writing.',
              example: 'An eloquent speaker.',
            ),
          ],
        ),
      ],
    );

    await storage.cacheEntry(entry);
    await storage.toggleFavorite(entry);

    expect(
      (await storage.loadCachedEntry('ELOQUENT'))
          ?.meanings
          .first
          .definitions
          .first
          .example,
      'An eloquent speaker.',
    );
    expect((await storage.loadFavorites()).single.word, 'eloquent');

    await storage.toggleFavorite(entry);
    expect(await storage.loadFavorites(), isEmpty);
  });

  test('reuses fresh dictionary cache and refreshes stale entries', () async {
    final storage = VocabularyStorage();
    const entry = DictionaryEntry(
      word: 'lexicon',
      meanings: [
        WordMeaning(
          partOfSpeech: 'noun',
          definitions: [
            WordDefinition(definition: 'A vocabulary of a language.'),
          ],
        ),
      ],
    );

    await storage.cacheEntry(entry);
    expect(await storage.isCacheFresh('LEXICON'), isTrue);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'wordiva_dictionary_cache_updated_v1',
      '{"lexicon":"2000-01-01T00:00:00.000Z"}',
    );
    expect(await storage.isCacheFresh('lexicon'), isFalse);
  });
}
