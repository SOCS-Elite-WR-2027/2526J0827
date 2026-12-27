import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/word_suggestion_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/live_dictionary_card.dart';

/// Search any English word against the live Dictionary API with
/// autocomplete suggestions and spelling correction.
class DictionaryLookupView extends StatefulWidget {
  const DictionaryLookupView({
    super.key,
    required this.controller,
    this.service,
    this.suggestionService,
    this.initialQuery,
  });

  final WordivaController controller;
  final DictionaryApiService? service;
  final WordSuggestionService? suggestionService;
  final String? initialQuery;

  @override
  State<DictionaryLookupView> createState() => _DictionaryLookupViewState();
}

class _DictionaryLookupViewState extends State<DictionaryLookupView> {
  final _inputController = TextEditingController();
  final _focusNode = FocusNode();
  late DictionaryApiService _service;
  WordSuggestionService? _ownedSuggestionService;
  late WordSuggestionService _suggestionService;
  Future<DictionaryLookupResult>? _future;
  Timer? _debounce;
  List<WordSuggestion> _prefixSuggestions = const [];
  List<WordSuggestion> _corrections = const [];
  bool _checkingSpelling = false;
  String _word = '';

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DictionaryApiService.shared;
    _ownedSuggestionService = widget.suggestionService == null
        ? WordSuggestionService(dictionaryService: _service)
        : null;
    _suggestionService = widget.suggestionService ?? _ownedSuggestionService!;
    final initial = widget.initialQuery == null
        ? ''
        : DictionaryApiService.normalizeWord(widget.initialQuery!);
    if (initial.isNotEmpty) {
      _inputController.text = initial;
      _word = initial;
      _future = _service.lookup(initial);
      unawaited(widget.controller.recordSearch(initial));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _inputController.dispose();
    _focusNode.dispose();
    _ownedSuggestionService?.dispose();
    super.dispose();
  }

  void _onInputChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      if (_prefixSuggestions.isNotEmpty) {
        setState(() => _prefixSuggestions = const []);
      }
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 220), () async {
      final suggestions = await _suggestionService.suggestionsForPrefix(
        value.trim(),
      );
      if (!mounted) return;
      if (_inputController.text.trim() == value.trim()) {
        setState(() => _prefixSuggestions = suggestions);
      }
    });
  }

  void _selectWord(String word) {
    _inputController.text = word;
    _lookup(word);
  }

  Future<void> _lookup(String raw) async {
    final clean = DictionaryApiService.normalizeWord(raw);
    if (clean.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Type a word to look up')));
      return;
    }
    _debounce?.cancel();
    _focusNode.unfocus();
    unawaited(widget.controller.recordSearch(clean));
    final future = _service.lookup(clean);
    setState(() {
      _word = clean;
      _future = future;
      _prefixSuggestions = const [];
      _corrections = const [];
      _checkingSpelling = false;
    });

    final result = await future;
    if (!mounted || _word != clean || result.isSuccess) return;

    setState(() => _checkingSpelling = true);
    final suggestions = await _suggestionService.spellingCorrections(clean);
    if (!mounted || _word != clean) return;
    setState(() {
      _checkingSpelling = false;
      _corrections = suggestions;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final quickWords = widget.controller.allWords.take(6).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        TextField(
          controller: _inputController,
          focusNode: _focusNode,
          textInputAction: TextInputAction.search,
          onChanged: _onInputChanged,
          onSubmitted: _lookup,
          decoration: InputDecoration(
            hintText: 'Look up any English word…',
            prefixIcon: const Icon(Icons.translate_rounded),
            suffixIcon: IconButton(
              tooltip: 'Search dictionary',
              onPressed: () => _lookup(_inputController.text),
              icon: const Icon(Icons.search_rounded),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final history = widget.controller.searchHistory;
            if (history.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Recent searches',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: widget.controller.clearSearchHistory,
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: history
                        .take(8)
                        .map(
                          (term) => InputChip(
                            label: Text(term),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _selectWord(term),
                            onDeleted: () =>
                                widget.controller.removeSearchHistory(term),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            );
          },
        ),
        if (_prefixSuggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.auto_fix_high_rounded,
                size: 16,
                color: scheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Word suggestions',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _prefixSuggestions
                .take(8)
                .map(
                  (suggestion) => ActionChip(
                    label: Text(suggestion.word),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _selectWord(suggestion.word),
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Try:',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            ...quickWords.map(
              (entry) => ActionChip(
                label: Text(entry.word),
                onPressed: () => _selectWord(entry.word),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_checkingSpelling) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text('Checking spelling for "$_word"…'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (_corrections.isNotEmpty) ...[
          Card(
            color: scheme.secondaryContainer.withValues(alpha: 0.55),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.spellcheck_rounded,
                        size: 18,
                        color: scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Did you mean?',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _corrections
                        .take(5)
                        .map(
                          (suggestion) => ActionChip(
                            avatar: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                            ),
                            label: Text(suggestion.word),
                            onPressed: () => _selectWord(suggestion.word),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (_future == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: 40,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Explore the live dictionary',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Search any English word for real definitions, phonetics, examples, and synonyms. Misspellings are corrected automatically.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          FutureBuilder<DictionaryLookupResult>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 12),
                          Text('Looking up "$_word"…'),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final result = snapshot.data;
              if (result == null || !result.isSuccess) {
                return LiveDictionaryCard(
                  word: _word,
                  service: _service,
                  controller: widget.controller,
                  onSelectWord: _selectWord,
                );
              }

              return LiveDictionaryCard(
                word: _word,
                service: _service,
                entry: result.entry,
                controller: widget.controller,
                onSelectWord: _selectWord,
              );
            },
          ),
      ],
    );
  }
}
