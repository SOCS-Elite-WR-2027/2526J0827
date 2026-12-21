import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/topic_chip_bar.dart';
import '../widgets/word_list_tile.dart';
import 'word_detail_screen.dart';

/// Search and filter screen for exploring the full offline word bank.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.controller,
    this.initialTopic,
  });

  final AppController controller;
  final WordTopic? initialTopic;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  WordTopic? _selectedTopic;
  WordDifficulty? _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    _selectedTopic = widget.initialTopic;
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTopic != oldWidget.initialTopic && widget.initialTopic != null) {
      setState(() => _selectedTopic = widget.initialTopic);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedTopic = null;
      _selectedDifficulty = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final results = widget.controller.repository.filterWords(
          query: _query,
          topic: _selectedTopic,
          difficulty: _selectedDifficulty,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Explore'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search words, meanings, or synonyms…',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close),
                                tooltip: 'Clear search',
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TopicChipBar(
                      selectedTopic: _selectedTopic,
                      onSelected: (topic) => setState(() => _selectedTopic = topic),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        ...WordDifficulty.values.map(
                          (difficulty) => ChoiceChip(
                            label: Text(difficulty.label),
                            selected: _selectedDifficulty == difficulty,
                            onSelected: (selected) => setState(
                              () => _selectedDifficulty = selected ? difficulty : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Text(
                          '${results.length} ${results.length == 1 ? 'word' : 'words'}',
                          style: textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const Spacer(),
                        if (_query.isNotEmpty ||
                            _selectedTopic != null ||
                            _selectedDifficulty != null)
                          TextButton(
                            onPressed: _clearFilters,
                            child: const Text('Reset filters'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: results.isEmpty
                          ? EmptyStateView(
                              icon: Icons.search_off,
                              title: 'No matching words',
                              message: 'Try a simpler keyword or clear your active filters.',
                              actionLabel: 'Reset filters',
                              onAction: _clearFilters,
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 20),
                              itemCount: results.length,
                              itemBuilder: (context, index) {
                                final word = results[index];
                                return WordListTile(
                                  word: word,
                                  isSaved: widget.controller.isSaved(word.id),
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
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
