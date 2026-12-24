import 'package:material_ui/material_ui.dart';
import 'package:wordiva/data/learning_data.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.onOpenWord,
    required this.onPracticeTopic,
  });
  final ValueChanged<String> onOpenWord;
  final ValueChanged<String> onPracticeTopic;
  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen>
    with TickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Vocabulary Topics'),
            Tab(text: 'Communication'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _TopicsTab(
                onOpenWord: widget.onOpenWord,
                onPracticeTopic: widget.onPracticeTopic,
              ),
              const _CommunicationTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopicsTab extends StatelessWidget {
  const _TopicsTab({
    required this.onOpenWord,
    required this.onPracticeTopic,
  });
  final ValueChanged<String> onOpenWord;
  final ValueChanged<String> onPracticeTopic;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Learn by topic',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Explore useful words for the moments that matter. Tap a word to see its full dictionary meaning or quiz yourself on the topic.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        ...kTopics.map(
          (t) => _TopicCard(
            topic: t,
            onOpenWord: onOpenWord,
            onPracticeTopic: onPracticeTopic,
          ),
        ),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.onOpenWord,
    required this.onPracticeTopic,
  });
  final VocabularyTopic topic;
  final ValueChanged<String> onOpenWord;
  final ValueChanged<String> onPracticeTopic;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.primary,
          child: Icon(topic.icon),
        ),
        title: Text(
          topic.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(topic.description),
        children: [
          for (final w in topic.words)
            ListTile(
              title: Text(
                w.word,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Text(w.meaning),
                  Text(
                    'Tamil: ${w.tamilMeaning}',
                    style: TextStyle(color: colors.primary),
                  ),
                  Text(
                    'Example: "${w.example}"',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                  Text(
                    'Usage: ${w.usage}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
              trailing: IconButton(
                tooltip: 'Look up in dictionary',
                icon: const Icon(Icons.search_rounded),
                onPressed: () => onOpenWord(w.word),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: () => onPracticeTopic(topic.name),
            icon: const Icon(Icons.quiz_outlined),
            label: Text('Practice ${topic.name} quiz'),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _CommunicationTab extends StatefulWidget {
  const _CommunicationTab();
  @override
  State<_CommunicationTab> createState() => _CommunicationTabState();
}

class _CommunicationTabState extends State<_CommunicationTab> {
  int _index = 0;
  final _controller = TextEditingController();
  bool _showExample = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final lesson = kCommunicationLessons[_index];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'English Communication',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Practice real-life conversations with simple Tamil meanings.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.primary,
                      child: Icon(lesson.icon),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        lesson.title,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${_index + 1}/${kCommunicationLessons.length}',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  lesson.prompt,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Write or practice your response...',
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: () =>
                          setState(() => _showExample = !_showExample),
                      child: Text(
                        _showExample ? 'Hide example' : 'Show example',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _index =
                            (_index - 1 + kCommunicationLessons.length) %
                            kCommunicationLessons.length;
                        _showExample = false;
                        _controller.clear();
                      }),
                      child: const Text('Previous'),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _index = (_index + 1) % kCommunicationLessons.length;
                        _showExample = false;
                        _controller.clear();
                      }),
                      child: const Text('Next'),
                    ),
                  ],
                ),
                if (_showExample) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Example (English)',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lesson.example,
                          style: TextStyle(color: colors.onSecondaryContainer),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Tamil meaning',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lesson.tamilMeaning,
                          style: TextStyle(color: colors.onSecondaryContainer),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Tips',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                ...lesson.tips.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quick communication phrases',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...kCommonSentences.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(p.$1),
              subtitle: Text(p.$2, style: TextStyle(color: colors.primary)),
              leading: const Icon(Icons.chat_bubble_outline_rounded),
            ),
          ),
        ),
      ],
    );
  }
}
