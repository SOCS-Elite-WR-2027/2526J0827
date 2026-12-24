import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/vocabulary_storage.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.onOpenWord,
    this.dataRevision,
  });
  final ValueChanged<String> onOpenWord;
  final ValueNotifier<int>? dataRevision;
  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final _storage = VocabularyStorage();
  List<DictionaryEntry> _favorites = [];
  List<String> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.dataRevision?.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.dataRevision?.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      _storage.loadFavorites(),
      _storage.loadHistory(),
    ]);
    if (!mounted) return;
    setState(() {
      _favorites = results[0] as List<DictionaryEntry>;
      _history = results[1] as List<String>;
      _loading = false;
    });
  }

  Future<void> _removeFavorite(String word) async {
    await _storage.removeFavorite(word);
    widget.dataRevision?.value++;
    await _load();
  }

  Future<void> _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear search history?'),
        content: const Text(
          'This will remove all recent searches from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _storage.clearHistory();
    widget.dataRevision?.value++;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Saved & History',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Your favourites and recent searches are stored on this device and available offline.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Favourite words',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (_favorites.isNotEmpty)
                Text(
                  '${_favorites.length}',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_favorites.isEmpty)
            _EmptyCard(
              icon: Icons.bookmark_add_outlined,
              title: 'No favourites yet',
              message: 'Search for a word and tap the bookmark icon to save it here.',
            )
          else
            ..._favorites.map(
              (entry) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.primary,
                    child: const Icon(Icons.bookmark_rounded),
                  ),
                  title: Text(
                    entry.word,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    entry.meanings.isNotEmpty
                        ? entry.meanings.first.definitions.first.definition
                        : 'Saved word',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => widget.onOpenWord(entry.word),
                  trailing: IconButton(
                    tooltip: 'Remove',
                    onPressed: () => _removeFavorite(entry.word),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent searches',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (_history.isNotEmpty)
                TextButton.icon(
                  onPressed: _clearHistory,
                  icon: const Icon(Icons.clear_all_rounded),
                  label: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (!_loading && _history.isEmpty)
            _EmptyCard(
              icon: Icons.history_rounded,
              title: 'No searches yet',
              message: 'Words you look up will appear here for quick access.',
            )
          else
            ..._history.map(
              (word) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.history_rounded),
                  title: Text(word),
                  trailing: const Icon(Icons.north_west_rounded, size: 18),
                  onTap: () => widget.onOpenWord(word),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, size: 34, color: colors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
