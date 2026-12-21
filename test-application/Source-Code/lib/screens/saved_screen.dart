import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/word_list_tile.dart';
import 'word_detail_screen.dart';

enum _SavedFilter { all, review, learned }

/// Saved words, review filters, and recent quiz history.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.onBrowseWords,
  });

  final AppController controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onBrowseWords;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  _SavedFilter _filter = _SavedFilter.all;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        final allSaved = widget.controller.savedWords;
        final filtered = switch (_filter) {
          _SavedFilter.all => allSaved,
          _SavedFilter.review =>
            allSaved.where((w) => !widget.controller.isLearned(w.id)).toList(),
          _SavedFilter.learned =>
            allSaved.where((w) => widget.controller.isLearned(w.id)).toList(),
        };
        final recentAttempts = widget.controller.progress.quizAttempts.take(5).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved'),
            actions: <Widget>[
              IconButton(
                onPressed: widget.onOpenSettings,
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: <Widget>[
                  SegmentedButton<_SavedFilter>(
                    segments: const <ButtonSegment<_SavedFilter>>[
                      ButtonSegment<_SavedFilter>(value: _SavedFilter.all, label: Text('All')),
                      ButtonSegment<_SavedFilter>(
                        value: _SavedFilter.review,
                        label: Text('Needs review'),
                      ),
                      ButtonSegment<_SavedFilter>(
                        value: _SavedFilter.learned,
                        label: Text('Learned'),
                      ),
                    ],
                    selected: <_SavedFilter>{_filter},
                    onSelectionChanged: (selection) => setState(() => _filter = selection.first),
                  ),
                  const SizedBox(height: 16),
                  if (filtered.isEmpty)
                    EmptyStateView(
                      icon: Icons.bookmark_border,
                      title: allSaved.isEmpty ? 'No saved words yet' : 'Nothing in this filter',
                      message: allSaved.isEmpty
                          ? 'Bookmark everyday words you want to revisit and practice.'
                          : 'Switch tabs or bookmark more words from Explore.',
                      actionLabel: allSaved.isEmpty ? 'Explore words' : null,
                      onAction: allSaved.isEmpty ? widget.onBrowseWords : null,
                    )
                  else
                    ...filtered.map(
                      (word) => WordListTile(
                        word: word,
                        isSaved: true,
                        isLearned: widget.controller.isLearned(word.id),
                        onToggleSaved: () => widget.controller.toggleSaved(word.id),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WordDetailScreen(
                                word: word,
                                controller: widget.controller,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  if (recentAttempts.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 22),
                    Text(
                      'Recent quiz results',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    ...recentAttempts.map(
                      (attempt) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(Icons.quiz_outlined, color: scheme.primary),
                          title: Text(attempt.topic.label),
                          subtitle: Text(
                            '${attempt.completedAt.year}-${attempt.completedAt.month.toString().padLeft(2, '0')}-${attempt.completedAt.day.toString().padLeft(2, '0')}',
                          ),
                          trailing: Text(
                            '${attempt.score}/${attempt.total}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
