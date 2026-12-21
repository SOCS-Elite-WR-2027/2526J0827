import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';

/// Horizontal chip bar for filtering words by topic.
class TopicChipBar extends StatelessWidget {
  const TopicChipBar({
    super.key,
    required this.selectedTopic,
    required this.onSelected,
  });

  final WordTopic? selectedTopic;
  final ValueChanged<WordTopic?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('All'),
              selected: selectedTopic == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          ...WordTopic.values.map(
            (topic) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(topic.label),
                selected: selectedTopic == topic,
                onSelected: (selected) => onSelected(selected ? topic : null),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
