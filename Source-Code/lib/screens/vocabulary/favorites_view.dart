import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/mastery_pill.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

typedef _FavoriteItem = ({
  String key,
  String display,
  WordEntry? curated,
  DictionaryEntry? live,
});

/// Lists saved favorite words from both the curated lexicon and live lookups,
/// with filtering, removal, and quick access to definitions.
class FavoritesView extends StatefulWidget {
  const FavoritesView({
    super.key,
    required this.controller,
    required this.onOpenLookup,
    this.service,
  });

  final WordivaController controller;
  final DictionaryApiService? service;
  final ValueChanged<String> onOpenLookup;

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  final _searchController = TextEditingController();
  String _query = '';
  late DictionaryApiService _service;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DictionaryApiService.shared;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  _FavoriteItem _resolve(String key) {
    final readable = key.replaceAll('_', ' ');
    WordEntry? curated;
    for (final entry in widget.controller.allWords) {
      if (entry.id == key || entry.word.toLowerCase() == readable) {
        curated = entry;
        break;
      }
    }
    final live = _service.cached(readable);
    return (
      key: key,
      display: curated?.word ?? live?.word ?? readable,
      curated: curated,
      live: live,
    );
  }

  String _subtitle(_FavoriteItem item) {
    if (item.curated != null) return item.curated!.plainEnglish;
    final meaning = item.live?.meanings.firstOrNull?.definitions.firstOrNull;
    return meaning?.definition ?? 'Saved from live dictionary lookup';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final normalized = _query.trim().toLowerCase();
        final items = widget.controller.favoriteKeys
            .map(_resolve)
            .where(
              (item) =>
                  normalized.isEmpty ||
                  item.display.toLowerCase().contains(normalized) ||
                  _subtitle(item).toLowerCase().contains(normalized),
            )
            .toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search your favorites…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${items.length} favorite${items.length == 1 ? '' : 's'}',
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 40,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.controller.favoriteKeys.isEmpty
                            ? 'No favorites yet'
                            : 'No matching favorites',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.controller.favoriteKeys.isEmpty
                            ? 'Tap the bookmark icon on any word or live dictionary entry to save it here.'
                            : 'Try a different search term.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (widget.controller.favoriteKeys.isEmpty) ...[
                        const SizedBox(height: 14),
                        FilledButton.tonal(
                          onPressed: () => widget.onOpenLookup(''),
                          child: const Text('Explore dictionary'),
                        ),
                      ],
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
                        for (var i = 0; i < items.length; i++) ...[
                          _FavoriteCard(
                            item: items[i],
                            controller: widget.controller,
                            onOpenLookup: widget.onOpenLookup,
                          ),
                          if (i < items.length - 1) const SizedBox(height: 10),
                        ],
                      ],
                    );
                  }
                  final rows = <Widget>[];
                  for (var i = 0; i < items.length; i += 2) {
                    final second = i + 1 < items.length ? items[i + 1] : null;
                    rows.add(
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _FavoriteCard(
                                item: items[i],
                                controller: widget.controller,
                                onOpenLookup: widget.onOpenLookup,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: second != null
                                  ? _FavoriteCard(
                                      item: second,
                                      controller: widget.controller,
                                      onOpenLookup: widget.onOpenLookup,
                                    )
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
      },
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.item,
    required this.controller,
    required this.onOpenLookup,
  });

  final _FavoriteItem item;
  final WordivaController controller;
  final ValueChanged<String> onOpenLookup;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final curated = item.curated;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: curated != null
            ? () => showWordDetailSheet(
                context: context,
                controller: controller,
                entry: curated,
              )
            : () => onOpenLookup(item.display),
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
                          item.display,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          curated != null
                              ? '${curated.phonetic} · ${curated.partOfSpeech}'
                              : 'Live dictionary favorite',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove favorite',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => controller.toggleFavorite(item.key),
                    icon: Icon(
                      Icons.bookmark_rounded,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                curated != null ? curated.plainEnglish : item.live != null ? _definition(item.live!) : 'Open to see live definitions.',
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
                  if (curated != null) ...[
                    CefrBadge(level: curated.cefr),
                    MasteryPill(status: controller.masteryOf(curated.id)),
                    Text(
                      curated.category.label,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ] else
                    Chip(
                      avatar: Icon(
                        Icons.cloud_done_rounded,
                        size: 14,
                        color: scheme.primary,
                      ),
                      label: const Text('Live'),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _definition(DictionaryEntry entry) {
    for (final meaning in entry.meanings) {
      for (final definition in meaning.definitions) {
        if (definition.definition.trim().isNotEmpty) {
          return definition.definition;
        }
      }
    }
    return 'Open to see live definitions.';
  }
}
