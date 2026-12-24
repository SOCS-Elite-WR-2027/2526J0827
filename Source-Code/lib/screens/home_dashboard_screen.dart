import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wordiva/data/learning_data.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/providers/auth_provider.dart';
import 'package:wordiva/providers/settings_provider.dart';
import 'package:wordiva/services/dictionary_service.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/services/vocabulary_storage.dart';
import 'package:wordiva/widgets/brand_mark.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.searchSeed,
    required this.onOpenWord,
    required this.onNavigateTab,
    required this.onFocusSearch,
    this.focusSearchSignal,
    this.dataRevision,
    this.httpClient,
    this.storage,
    this.progressStorage,
  });
  final ValueNotifier<String?> searchSeed;
  final ValueChanged<String> onOpenWord;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onFocusSearch;
  final ValueNotifier<int>? focusSearchSignal;
  final ValueNotifier<int>? dataRevision;
  final http.Client? httpClient;
  final VocabularyStorage? storage;
  final ProgressStorage? progressStorage;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  late final DictionaryService _dictionary;
  late final VocabularyStorage _storage;
  late final ProgressStorage _progressStorage;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();
  final _audioPlayer = AudioPlayer();
  Timer? _suggestionTimer;
  int _lookupSequence = 0;
  int _suggestionSequence = 0;
  bool _loading = false;
  bool _loadingSuggestions = false;
  bool _dailyLoading = true;
  String? _message;
  String? _suggestionMessage;
  String? _dailyMessage;
  DictionaryEntry? _entry;
  DictionaryEntry? _dailyEntry;
  List<String> _suggestions = [];
  List<String> _history = [];
  List<DictionaryEntry> _favorites = [];
  Map<String, int> _progress = {'score': 0, 'total': 0, 'practice': 0};

  static const _dailyWords = [
    'curiosity',
    'resilient',
    'eloquent',
    'serendipity',
    'meticulous',
    'ubiquitous',
    'pragmatic',
    'articulate',
    'diligent',
    'innovative',
  ];

  @override
  void initState() {
    super.initState();
    _dictionary = DictionaryService(client: widget.httpClient);
    _storage = widget.storage ?? VocabularyStorage();
    _progressStorage = widget.progressStorage ?? ProgressStorage();
    _initialize();
    _loadDailyWord();
    widget.searchSeed.addListener(_handleSeed);
    widget.focusSearchSignal?.addListener(_handleFocusSignal);
    widget.dataRevision?.addListener(_initialize);
  }

  void _handleFocusSignal() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    _searchFocus.requestFocus();
  }

  void _handleSeed() {
    final word = widget.searchSeed.value;
    if (word != null && word.trim().isNotEmpty) {
      _searchController.text = word;
      _lookup(word);
      widget.searchSeed.value = null;
    }
  }

  Future<void> _initialize() async {
    try {
      final results = await Future.wait([
        _storage.loadHistory(),
        _storage.loadFavorites(),
        _progressStorage.load(),
      ]);
      if (!mounted) return;
      setState(() {
        _history = results[0] as List<String>;
        _favorites = results[1] as List<DictionaryEntry>;
        _progress = results[2] as Map<String, int>;
      });
    } catch (e) {
      _showMessage('Could not load saved data: $e');
    }
  }

  Future<void> _loadDailyWord() async {
    final index =
        DateTime.now().difference(DateTime(2024)).inDays % _dailyWords.length;
    final word = _dailyWords[index];
    try {
      final cached = await _storage.loadCachedEntry(word);
      if (cached != null && mounted) {
        setState(() => _dailyEntry = cached);
        if (await _storage.isCacheFresh(word)) {
          if (mounted) setState(() => _dailyLoading = false);
          return;
        }
      }
      final entry = await _dictionary.lookup(word);
      await _storage.cacheEntry(entry);
      if (mounted) {
        setState(() {
          _dailyEntry = entry;
          _dailyLoading = false;
          _dailyMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dailyLoading = false;
        _dailyMessage = _dailyEntry == null
            ? networkErrorMessage(e)
            : 'Showing your saved daily word. Connect to refresh.';
      });
    }
  }

  Future<void> _lookup(String rawWord) async {
    final word = rawWord.trim();
    if (word.isEmpty) {
      _showMessage('Enter a word to search.');
      return;
    }
    if (word.length < 2) {
      _showMessage('Please enter at least 2 letters.');
      return;
    }
    final sequence = ++_lookupSequence;
    setState(() {
      _loading = true;
      _message = null;
      _suggestions = [];
      _suggestionMessage = null;
    });
    try {
      final cached = await _storage.loadCachedEntry(word);
      if (cached != null && mounted && sequence == _lookupSequence) {
        setState(() {
          _entry = cached;
          _loading = false;
        });
        if (await _storage.isCacheFresh(word)) {
          await _storage.addHistory(cached.word);
          final history = await _storage.loadHistory();
          if (mounted && sequence == _lookupSequence) {
            setState(() => _history = history);
          }
          return;
        }
      }
      final entry = await _dictionary.lookup(word);
      await _storage.cacheEntry(entry);
      await _storage.addHistory(entry.word);
      final history = await _storage.loadHistory();
      if (mounted && sequence == _lookupSequence) {
        setState(() {
          _entry = entry;
          _history = history;
          _loading = false;
          _message = null;
        });
      }
    } on WordNotFoundException {
      if (mounted && sequence == _lookupSequence) {
        setState(() {
          _entry = null;
          _loading = false;
          _message =
              'No dictionary entry found for "$word". Try a suggestion below.';
        });
      }
      await _fetchSuggestions(word, force: true);
    } catch (e) {
      if (!mounted || sequence != _lookupSequence) return;
      setState(() {
        _loading = false;
        _message = _entry == null
            ? networkErrorMessage(e)
            : 'Showing saved entry. ${networkErrorMessage(e)}';
      });
    }
  }

  void _onSearchChanged(String value) {
    _suggestionTimer?.cancel();
    final sequence = ++_suggestionSequence;
    if (value.trim().length < 2) {
      setState(() {
        _suggestions = [];
        _suggestionMessage = null;
        _loadingSuggestions = false;
      });
      return;
    }
    _suggestionTimer = Timer(
      const Duration(milliseconds: 350),
      () => _fetchSuggestions(value, sequence: sequence),
    );
  }

  Future<void> _fetchSuggestions(
    String query, {
    int? sequence,
    bool force = false,
  }) async {
    final requestSequence = sequence ?? ++_suggestionSequence;
    if (!force && query.trim().length < 2) return;
    if (mounted) {
      setState(() {
        _loadingSuggestions = true;
        _suggestionMessage = null;
      });
    }
    try {
      final suggestions = await _dictionary.suggestions(query);
      if (!mounted || requestSequence != _suggestionSequence) return;
      setState(() {
        _suggestions = suggestions;
        _loadingSuggestions = false;
      });
    } catch (e) {
      if (!mounted || requestSequence != _suggestionSequence) return;
      setState(() {
        _loadingSuggestions = false;
        _suggestionMessage = networkErrorMessage(e);
      });
    }
  }

  Future<void> _toggleFavorite(DictionaryEntry entry) async {
    try {
      await _storage.toggleFavorite(entry);
      final favorites = await _storage.loadFavorites();
      if (mounted) setState(() => _favorites = favorites);
      widget.dataRevision?.value++;
    } catch (e) {
      _showMessage('Could not update favorites: $e');
    }
  }

  Future<void> _playPronunciation(DictionaryEntry entry) async {
    final url = entry.audioUrl;
    if (url == null) {
      _showMessage('Audio pronunciation is not available for this word.');
      return;
    }
    try {
      await _audioPlayer.play(UrlSource(url));
    } catch (_) {
      _showMessage('The pronunciation audio could not be played.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openWord(String word) {
    _searchController.text = word;
    _lookup(word);
  }

  @override
  void dispose() {
    widget.searchSeed.removeListener(_handleSeed);
    widget.focusSearchSignal?.removeListener(_handleFocusSignal);
    widget.dataRevision?.removeListener(_initialize);
    _suggestionTimer?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    _dictionary.close();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final settings = context.watch<SettingsProvider>();
    final name = user?.fullName.split(' ').first ?? 'Learner';
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: () async {
        await _initialize();
        await _loadDailyWord();
      },
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final markSize = constraints.maxWidth < 320
                  ? 48.0
                  : constraints.maxWidth < 600
                  ? 56.0
                  : 64.0;
              return Row(
                children: [
                  WordivaMark(size: markSize),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, $name',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                        Text(
                          'Grow your vocabulary. Find your voice.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          _SearchBox(
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: _onSearchChanged,
            onSearch: _lookup,
            onSuggestion: (w) {
              _searchController.text = w;
              _lookup(w);
            },
            suggestions: _suggestions,
            loadingSuggestions: _loadingSuggestions,
            suggestionMessage: _suggestionMessage,
          ),
          if (_loading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (_message != null) ...[
            const SizedBox(height: 10),
            _InfoBanner(message: _message!, isError: true),
          ],
          if (_entry != null) ...[
            const SizedBox(height: 16),
            _WordResultCard(
              entry: _entry!,
              isFavorite: _favorites.any(
                (f) => f.word.toLowerCase() == _entry!.word.toLowerCase(),
              ),
              onToggleFavorite: () => _toggleFavorite(_entry!),
              onPlay: () => _playPronunciation(_entry!),
            ),
          ],
          const SizedBox(height: 22),
          _DailyWordCard(
            entry: _dailyEntry,
            loading: _dailyLoading,
            message: _dailyMessage,
            isFavorite:
                _dailyEntry != null &&
                _favorites.any(
                  (f) =>
                      f.word.toLowerCase() == _dailyEntry!.word.toLowerCase(),
                ),
            notificationEnabled: settings.dailyWordNotification,
            onToggleNotification: () async {
              await settings.setDailyWordNotification(
                !settings.dailyWordNotification,
              );
              final message = settings.notificationMessage;
              if (message != null && mounted) _showMessage(message);
            },
            onOpen: _dailyEntry == null
                ? null
                : () => _openWord(_dailyEntry!.word),
            onSave: _dailyEntry == null
                ? null
                : () => _toggleFavorite(_dailyEntry!),
            onPlay: _dailyEntry == null
                ? null
                : () => _playPronunciation(_dailyEntry!),
          ),
          const SizedBox(height: 20),
          Text(
            'Explore Wordiva',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final cross = constraints.maxWidth > 700 ? 4 : 2;
              return GridView.count(
                crossAxisCount: cross,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: constraints.maxWidth < 400 ? 1 : 1.15,
                children: [
                  _DashCard(
                    icon: Icons.menu_book_rounded,
                    title: 'Dictionary',
                    subtitle: 'Search any word',
                    color: const Color(0xFF5B55C8),
                    onTap: widget.onFocusSearch,
                  ),
                  _DashCard(
                    icon: Icons.category_outlined,
                    title: 'Categories',
                    subtitle: '${kTopics.length} topics',
                    color: const Color(0xFF0F766E),
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  _DashCard(
                    icon: Icons.quiz_outlined,
                    title: 'Quiz',
                    subtitle: 'Test yourself',
                    color: const Color(0xFFB45309),
                    onTap: () => widget.onNavigateTab(2),
                  ),
                  _DashCard(
                    icon: Icons.bookmark_rounded,
                    title: 'Favourites',
                    subtitle: '${_favorites.length} saved',
                    color: const Color(0xFFBE185D),
                    onTap: () => widget.onNavigateTab(3),
                  ),
                  _DashCard(
                    icon: Icons.forum_outlined,
                    title: 'Communication',
                    subtitle: 'Real-life practice',
                    color: const Color(0xFF1D4ED8),
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  _DashCard(
                    icon: Icons.history_rounded,
                    title: 'Recent',
                    subtitle: '${_history.length} searches',
                    color: const Color(0xFF6D28D9),
                    onTap: () => widget.onNavigateTab(3),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          _ProgressCard(
            progress: _progress,
            favorites: _favorites.length,
            history: _history.length,
          ),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent searches',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onNavigateTab(3),
                  child: const Text('See all'),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _history
                  .take(10)
                  .map(
                    (w) => ActionChip(
                      avatar: const Icon(Icons.history, size: 16),
                      label: Text(w),
                      onPressed: () => _openWord(w),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSearch,
    required this.onSuggestion,
    required this.suggestions,
    required this.loadingSuggestions,
    required this.suggestionMessage,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSuggestion;
  final List<String> suggestions;
  final bool loadingSuggestions;
  final String? suggestionMessage;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('word-search-field'),
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: onSearch,
          decoration: InputDecoration(
            hintText: 'Search any English word...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton.filled(
              tooltip: 'Search',
              onPressed: () => onSearch(controller.text),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ),
        ),
        if (loadingSuggestions)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (suggestions.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: suggestions
                  .map(
                    (word) => ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.spellcheck_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      title: Text(word),
                      onTap: () => onSuggestion(word),
                    ),
                  )
                  .toList(),
            ),
          ),
        if (suggestionMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              suggestionMessage!,
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message, this.isError = false});
  final String message;
  final bool isError;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isError ? colors.errorContainer : colors.secondaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: TextStyle(color: fg))),
        ],
      ),
    );
  }
}

class _WordResultCard extends StatefulWidget {
  const _WordResultCard({
    required this.entry,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onPlay,
  });
  final DictionaryEntry entry;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onPlay;

  @override
  State<_WordResultCard> createState() => _WordResultCardState();
}

class _WordResultCardState extends State<_WordResultCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final colors = Theme.of(context).colorScheme;
    final meanings = _showAll ? entry.meanings : entry.meanings.take(3).toList();
    final extraMeanings = entry.meanings.length > 3 || entry.meanings.any(
      (m) => m.definitions.length > 3,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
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
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (entry.phonetic != null && entry.phonetic!.isNotEmpty)
                        Text(
                          entry.phonetic!,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.primary),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Play pronunciation',
                  onPressed: widget.onPlay,
                  icon: const Icon(Icons.volume_up_rounded),
                ),
                IconButton(
                  tooltip: widget.isFavorite
                      ? 'Remove from favourites'
                      : 'Save to favourites',
                  onPressed: widget.onToggleFavorite,
                  icon: Icon(
                    widget.isFavorite
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final meaning in meanings) ...[
              if (meaning.partOfSpeech.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Pill(label: meaning.partOfSpeech),
                ),
              for (var i = 0;
                  i < (_showAll
                      ? meaning.definitions.length
                      : meaning.definitions.take(3).length);
                  i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. ',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          meaning.definitions[i].definition,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                if (meaning.definitions[i].example case final ex?)
                  Padding(
                    padding: const EdgeInsets.only(left: 20, bottom: 10),
                    child: Text(
                      '"$ex"',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 6),
            ],
            if (extraMeanings)
              TextButton.icon(
                onPressed: () => setState(() => _showAll = !_showAll),
                icon: Icon(
                  _showAll
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                ),
                label: Text(_showAll ? 'Show fewer details' : 'Show all details'),
              ),
            if (entry.synonyms.isNotEmpty)
              _RelationRow(title: 'Synonyms', words: entry.synonyms),
            if (entry.antonyms.isNotEmpty)
              _RelationRow(title: 'Antonyms', words: entry.antonyms),
          ],
        ),
      ),
    );
  }
}

class _RelationRow extends StatelessWidget {
  const _RelationRow({required this.title, required this.words});
  final String title;
  final List<String> words;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '$title:',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          ...words.take(8).map((w) => _Pill(label: w)),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: colors.onSecondaryContainer),
      ),
    );
  }
}

class _DailyWordCard extends StatelessWidget {
  const _DailyWordCard({
    required this.entry,
    required this.loading,
    required this.message,
    required this.isFavorite,
    required this.notificationEnabled,
    required this.onToggleNotification,
    required this.onOpen,
    required this.onSave,
    required this.onPlay,
  });
  final DictionaryEntry? entry;
  final bool loading;
  final String? message;
  final bool isFavorite;
  final bool notificationEnabled;
  final VoidCallback onToggleNotification;
  final VoidCallback? onOpen;
  final VoidCallback? onSave;
  final VoidCallback? onPlay;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            colors.primaryContainer,
            colors.primaryContainer.withValues(alpha: 0.45),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_sunny_outlined, size: 18, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                'WORD OF THE DAY',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: notificationEnabled
                    ? 'Turn off Word of the Day notifications'
                    : 'Turn on Word of the Day notifications',
                onPressed: onToggleNotification,
                icon: Icon(
                  notificationEnabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_none_outlined,
                  color: notificationEnabled ? colors.primary : null,
                ),
              ),
              if (onPlay != null)
                IconButton(
                  tooltip: 'Play pronunciation',
                  onPressed: onPlay,
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              if (onSave != null)
                IconButton(
                  tooltip: isFavorite ? 'Saved' : 'Save to favourites',
                  onPressed: onSave,
                  icon: Icon(
                    isFavorite
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_add_outlined,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (entry != null) ...[
            Text(
              entry!.word,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (entry!.phonetic != null)
              Text(entry!.phonetic!, style: TextStyle(color: colors.primary)),
            if (entry!.meanings.isNotEmpty &&
                entry!.meanings.first.partOfSpeech.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _Pill(label: entry!.meanings.first.partOfSpeech),
              ),
            const SizedBox(height: 6),
            Text(
              entry!.meanings.first.definitions.first.definition,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (entry!.meanings.first.definitions.first.example case final ex?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '"$ex"',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: onOpen,
              child: const Text('Explore word'),
            ),
          ] else if (loading) ...[
            const SizedBox(height: 8),
            const CircularProgressIndicator(),
            const SizedBox(height: 8),
            const Text('Loading today\'s word...'),
          ] else
            Text(message ?? 'Today\'s word is unavailable. Pull to refresh.'),
        ],
      ),
    );
  }
}

class _DashCard extends StatelessWidget {
  const _DashCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                foregroundColor: color,
                child: Icon(icon),
              ),
              const Spacer(),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.progress,
    required this.favorites,
    required this.history,
  });
  final Map<String, int> progress;
  final int favorites;
  final int history;
  @override
  Widget build(BuildContext context) {
    final score = progress['score'] ?? 0;
    final total = progress['total'] ?? 0;
    final pct = total == 0 ? 0.0 : score / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Learning progress',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _Stat(value: '$favorites', label: 'Saved'),
                _Stat(value: '$history', label: 'Searched'),
                _Stat(value: '$score/$total', label: 'Quiz score'),
                _Stat(
                  value: '${progress['practice'] ?? 0}',
                  label: 'Practices',
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: pct, minHeight: 8),
            ),
            const SizedBox(height: 6),
            Text(
              total == 0
                  ? 'Take a quiz to start tracking your progress.'
                  : '${(pct * 100).round()}% quiz accuracy',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
