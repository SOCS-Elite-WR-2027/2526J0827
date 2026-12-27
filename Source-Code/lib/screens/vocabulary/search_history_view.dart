import 'package:material_ui/material_ui.dart';
import 'package:wordiva/state/wordiva_controller.dart';

/// Displays recent dictionary searches with quick replay, single removal,
/// and clear-all controls.
class SearchHistoryView extends StatelessWidget {
  const SearchHistoryView({
    super.key,
    required this.controller,
    required this.onOpenLookup,
  });

  final WordivaController controller;
  final ValueChanged<String> onOpenLookup;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final history = controller.searchHistory;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Most recent ${history.length} search${history.length == 1 ? '' : 'es'}',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (history.isNotEmpty)
                  TextButton.icon(
                    onPressed: controller.clearSearchHistory,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('Clear all'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (history.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 40,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text('No search history yet', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Words you look up in the live dictionary will appear here for quick replay.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.tonal(
                        onPressed: () => onOpenLookup(''),
                        child: const Text('Search dictionary'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < history.length; i++) ...[
                      ListTile(
                        leading: Icon(
                          Icons.history_rounded,
                          color: scheme.primary,
                        ),
                        title: Text(history[i]),
                        subtitle: Text(
                          i == 0 ? 'Most recent' : 'Searched earlier',
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove "${history[i]}"',
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              controller.removeSearchHistory(history[i]),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                        onTap: () => onOpenLookup(history[i]),
                      ),
                      if (i < history.length - 1)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
