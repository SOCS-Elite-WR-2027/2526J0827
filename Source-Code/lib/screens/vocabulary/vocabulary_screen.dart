import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/screens/vocabulary/categories_view.dart';
import 'package:wordiva/screens/vocabulary/dictionary_lookup_view.dart';
import 'package:wordiva/screens/vocabulary/favorites_view.dart';
import 'package:wordiva/screens/vocabulary/flashcards_view.dart';
import 'package:wordiva/screens/vocabulary/search_history_view.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/mastery_pill.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

/// Toggle between browsing the searchable lexicon and active flashcard recall.
enum VocabularyStudyMode {
  browse,
  flashcards,
  dictionary,
  categories,
  favorites,
  history,
}

/// Vocabulary Explorer with search, category/CEFR filters, and Flashcard Studio.
class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({
    super.key,
    required this.controller,
    required this.modeNotifier,
  });

  final WordivaController controller;
  final ValueNotifier<VocabularyStudyMode> modeNotifier;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _lookupInitialQuery = '';
  WordCategory? _selectedCategory;
  bool _savedOnly = false;
  CefrLevel? _selectedCefr;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<WordEntry> _filteredWords(WordivaController controller) {
    final normalized = _query.trim().toLowerCase();
    return controller.allWords.where((entry) {
      if (_savedOnly && !controller.isBookmarked(entry.id)) return false;
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (_selectedCefr != null && entry.cefr != _selectedCefr) return false;
      if (normalized.isEmpty) return true;

      return entry.word.toLowerCase().contains(normalized) ||
          entry.plainEnglish.toLowerCase().contains(normalized) ||
          entry.definition.toLowerCase().contains(normalized) ||
          entry.collocations.any((c) => c.toLowerCase().contains(normalized)) ||
          entry.synonyms.any((s) => s.toLowerCase().contains(normalized));
    }).toList();
  }

  void _openLookup(String term) {
    _lookupInitialQuery = term;
    widget.modeNotifier.value = VocabularyStudyMode.dictionary;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VocabularyStudyMode>(
      valueListenable: widget.modeNotifier,
      builder: (context, studyMode, _) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final textTheme = Theme.of(context).textTheme;
            final scheme = Theme.of(context).colorScheme;
            final filtered = _filteredWords(widget.controller);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final modeButton = SegmentedButton<VocabularyStudyMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: VocabularyStudyMode.browse,
                            icon: Icon(Icons.menu_book_rounded, size: 18),
                            label: Text('Browse'),
                          ),
                          ButtonSegment(
                            value: VocabularyStudyMode.flashcards,
                            icon: Icon(Icons.style_rounded, size: 18),
                            label: Text('Cards'),
                          ),
                          ButtonSegment(
                            value: VocabularyStudyMode.dictionary,
                            icon: Icon(Icons.translate_rounded, size: 18),
                            label: Text('Lookup'),
                          ),
                          ButtonSegment(
                            value: VocabularyStudyMode.categories,
                            icon: Icon(Icons.category_rounded, size: 18),
                            label: Text('Categories'),
                          ),
                          ButtonSegment(
                            value: VocabularyStudyMode.favorites,
                            icon: Icon(Icons.bookmark_rounded, size: 18),
                            label: Text('Favorites'),
                          ),
                          ButtonSegment(
                            value: VocabularyStudyMode.history,
                            icon: Icon(Icons.history_rounded, size: 18),
                            label: Text('History'),
                          ),
                        ],
                        selected: {studyMode},
                        onSelectionChanged: (selection) {
                          widget.modeNotifier.value = selection.first;
                        },
                      );
                      final heading = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Vocabulary Studio',
                            style: textTheme.headlineSmall,
                          ),
                          Text(
                            '${widget.controller.allWords.length} high-impact words & idioms',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      );

                      if (constraints.maxWidth < 860) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heading,
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: modeButton,
                            ),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: heading),
                          const SizedBox(width: 12),
                          modeButton,
                        ],
                      );
                    },
                  ),
                ),
                Expanded(
                  child: switch (studyMode) {
                    VocabularyStudyMode.flashcards => FlashcardsView(
                      controller: widget.controller,
                    ),
                    VocabularyStudyMode.dictionary => DictionaryLookupView(
                      key: ValueKey(_lookupInitialQuery),
                      controller: widget.controller,
                      initialQuery: _lookupInitialQuery,
                    ),
                    VocabularyStudyMode.favorites => FavoritesView(
                      controller: widget.controller,
                      onOpenLookup: _openLookup,
                    ),
                    VocabularyStudyMode.history => SearchHistoryView(
                      controller: widget.controller,
                      onOpenLookup: _openLookup,
                    ),
                    VocabularyStudyMode.categories => CategoriesView(
                      controller: widget.controller,
                      onOpenCategory: (category) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CategoryStudyScreen(
                              controller: widget.controller,
                              category: category,
                            ),
                          ),
                        );
                      },
                    ),
                    VocabularyStudyMode.browse => _BrowseLexiconView(
                      controller: widget.controller,
                      words: filtered,
                      searchController: _searchController,
                      query: _query,
                      savedOnly: _savedOnly,
                      selectedCategory: _selectedCategory,
                      selectedCefr: _selectedCefr,
                      onQueryChanged: (value) => setState(() => _query = value),
                      onClearSearch: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      onSelectSavedOnly: () => setState(() {
                        _savedOnly = !_savedOnly;
                        if (_savedOnly) _selectedCategory = null;
                      }),
                      onSelectCategory: (category) => setState(() {
                        _savedOnly = false;
                        _selectedCategory = category;
                      }),
                      onSelectCefr: (level) => setState(() {
                        _selectedCefr = _selectedCefr == level ? null : level;
                      }),
                      onResetFilters: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                          _savedOnly = false;
                          _selectedCategory = null;
                          _selectedCefr = null;
                        });
                      },
                    ),
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _BrowseLexiconView extends StatelessWidget {
  const _BrowseLexiconView({
    required this.controller,
    required this.words,
    required this.searchController,
    required this.query,
    required this.savedOnly,
    required this.selectedCategory,
    required this.selectedCefr,
    required this.onQueryChanged,
    required this.onClearSearch,
    required this.onSelectSavedOnly,
    required this.onSelectCategory,
    required this.onSelectCefr,
    required this.onResetFilters,
  });

  final WordivaController controller;
  final List<WordEntry> words;
  final TextEditingController searchController;
  final String query;
  final bool savedOnly;
  final WordCategory? selectedCategory;
  final CefrLevel? selectedCefr;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onSelectSavedOnly;
  final ValueChanged<WordCategory?> onSelectCategory;
  final ValueChanged<CefrLevel> onSelectCefr;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        TextField(
          controller: searchController,
          onChanged: onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search words, meanings, collocations...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: onClearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: !savedOnly && selectedCategory == null,
                onSelected: (_) => onSelectCategory(null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                avatar: const Icon(Icons.bookmark_rounded, size: 16),
                label: Text('Saved (${controller.bookmarkedWords.length})'),
                selected: savedOnly,
                onSelected: (_) => onSelectSavedOnly(),
              ),
              ...WordCategory.values.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: Text(cat.label),
                    selected: !savedOnly && selectedCategory == cat,
                    onSelected: (_) =>
                        onSelectCategory(selectedCategory == cat ? null : cat),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'Level:',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: CefrLevel.values
                      .map(
                        (level) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(level.code),
                            selected: selectedCefr == level,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => onSelectCefr(level),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            Text(
              '${words.length} shown',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (words.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text('No matching words found', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Try clearing one of your filters or search terms.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonal(
                    onPressed: onResetFilters,
                    child: const Text('Reset filters'),
                  ),
                ],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 740;
              if (!twoCols) {
                return Column(
                  children: [
                    for (var i = 0; i < words.length; i++) ...[
                      _WordCard(controller: controller, entry: words[i]),
                      if (i < words.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                );
              }

              final rows = <Widget>[];
              for (var i = 0; i < words.length; i += 2) {
                final first = words[i];
                final second = i + 1 < words.length ? words[i + 1] : null;
                rows.add(
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _WordCard(
                            controller: controller,
                            entry: first,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: second != null
                              ? _WordCard(controller: controller, entry: second)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Column(children: rows);
            },
          ),
      ],
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.controller, required this.entry});

  final WordivaController controller;
  final WordEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bookmarked = controller.isBookmarked(entry.id);
    final mastery = controller.masteryOf(entry.id);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showWordDetailSheet(
          context: context,
          controller: controller,
          entry: entry,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.word,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${entry.phonetic} · ${entry.partOfSpeech}',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: bookmarked ? 'Remove bookmark' : 'Save word',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => controller.toggleBookmark(entry.id),
                    icon: Icon(
                      bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: bookmarked
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.plainEnglish,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(height: 1.38),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CefrBadge(level: entry.cefr),
                  MasteryPill(status: mastery),
                  Text(
                    entry.category.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
