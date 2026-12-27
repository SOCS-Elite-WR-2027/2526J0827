import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/services/pronunciation_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/mastery_pill.dart';

enum _DeckScope { priority, saved, all }

/// Spaced-repetition style flip flashcards with confidence grading.
class FlashcardsView extends StatefulWidget {
  const FlashcardsView({super.key, required this.controller, this.category});

  final WordivaController controller;
  final WordCategory? category;

  @override
  State<FlashcardsView> createState() => _FlashcardsViewState();
}

class _FlashcardsViewState extends State<FlashcardsView> {
  _DeckScope _scope = _DeckScope.priority;
  List<WordEntry> _deck = [];
  int _index = 0;
  bool _revealed = false;
  int _reviewedInSession = 0;
  bool _sessionComplete = false;

  @override
  void initState() {
    super.initState();
    _rebuildDeck(resetIndex: true);
  }

  void _rebuildDeck({required bool resetIndex}) {
    final allOrdered = widget.category == null
        ? widget.controller.dueFlashcards
        : widget.controller.dueFlashcards
              .where((w) => w.category == widget.category)
              .toList();
    final filtered = switch (_scope) {
      _DeckScope.priority =>
        allOrdered
            .where(
              (w) =>
                  widget.controller.masteryOf(w.id) != MasteryStatus.mastered,
            )
            .toList(),
      _DeckScope.saved =>
        allOrdered.where((w) => widget.controller.isBookmarked(w.id)).toList(),
      _DeckScope.all => allOrdered,
    };

    _deck = filtered.isEmpty && _scope == _DeckScope.priority
        ? allOrdered
        : filtered;
    if (resetIndex) {
      _index = 0;
      _revealed = false;
      _sessionComplete = false;
      _reviewedInSession = 0;
    }
  }

  Future<void> _gradeCurrent(MasteryStatus status) async {
    if (_deck.isEmpty || _index >= _deck.length) return;
    final current = _deck[_index];
    await widget.controller.reviewWord(current.id, status);
    if (!mounted) return;

    setState(() {
      _reviewedInSession++;
      if (_index + 1 >= _deck.length) {
        _sessionComplete = true;
      } else {
        _index++;
        _revealed = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.wordivaPalette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Priority Queue'),
                selected: _scope == _DeckScope.priority,
                onSelected: (_) => setState(() {
                  _scope = _DeckScope.priority;
                  _rebuildDeck(resetIndex: true);
                }),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(
                  'Saved (${widget.controller.bookmarkedWords.length})',
                ),
                selected: _scope == _DeckScope.saved,
                onSelected: (_) => setState(() {
                  _scope = _DeckScope.saved;
                  _rebuildDeck(resetIndex: true);
                }),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('All (${widget.controller.allWords.length})'),
                selected: _scope == _DeckScope.all,
                onSelected: (_) => setState(() {
                  _scope = _DeckScope.all;
                  _rebuildDeck(resetIndex: true);
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_deck.isEmpty)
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
                  Text('No saved cards yet', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Bookmark words while browsing or switch back to Priority Queue.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonal(
                    onPressed: () => setState(() {
                      _scope = _DeckScope.priority;
                      _rebuildDeck(resetIndex: true);
                    }),
                    child: const Text('Use Priority Queue'),
                  ),
                ],
              ),
            ),
          )
        else if (_sessionComplete)
          Card(
            color: palette.successContainer,
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: [
                  Icon(
                    Icons.celebration_rounded,
                    size: 44,
                    color: palette.onSuccessContainer,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Deck Complete!',
                    style: textTheme.headlineSmall?.copyWith(
                      color: palette.onSuccessContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You reviewed $_reviewedInSession flashcard${_reviewedInSession == 1 ? '' : 's'} in this round.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSuccessContainer,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => setState(() {
                      _rebuildDeck(resetIndex: true);
                    }),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Start Another Round'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Row(
            children: [
              Text(
                'Card ${_index + 1} of ${_deck.length}',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              Text(
                '$_reviewedInSession reviewed this session',
                style: textTheme.labelMedium?.copyWith(color: scheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (_index + 1) / _deck.length,
              minHeight: 7,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _FlipCard(
                entry: _deck[_index],
                mastery: widget.controller.masteryOf(_deck[_index].id),
                revealed: _revealed,
                onFlip: () => setState(() => _revealed = !_revealed),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _revealed
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                _gradeCurrent(MasteryStatus.learning),
                            child: const Text('Again'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.tonal(
                            onPressed: () =>
                                _gradeCurrent(MasteryStatus.familiar),
                            child: const Text('Good'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () =>
                                _gradeCurrent(MasteryStatus.mastered),
                            child: const Text('Mastered'),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () => setState(() => _revealed = true),
                        icon: const Icon(Icons.visibility_rounded),
                        label: const Text('Reveal Meaning & Example'),
                      ),
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.entry,
    required this.mastery,
    required this.revealed,
    required this.onFlip,
  });

  final WordEntry entry;
  final MasteryStatus mastery;
  final bool revealed;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onFlip,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: revealed ? math.pi : 0),
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeInOutCubic,
        builder: (context, angle, _) {
          final isBack = angle > (math.pi / 2);
          final displayAngle = isBack ? angle - math.pi : angle;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(displayAngle),
            child: isBack
                ? _CardBack(entry: entry, mastery: mastery)
                : _CardFront(entry: entry, mastery: mastery),
          );
        },
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.entry, required this.mastery});

  final WordEntry entry;
  final MasteryStatus mastery;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 290),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CefrBadge(level: entry.cefr),
              const SizedBox(width: 8),
              MasteryPill(status: mastery),
              const Spacer(),
              IconButton.filledTonal(
                tooltip: 'Listen',
                onPressed: () => const PronunciationService().speak(entry.word),
                icon: const Icon(Icons.volume_up_rounded, size: 20),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Column(
              children: [
                Text(
                  entry.word,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${entry.phonetic}  ·  ${entry.syllableText}',
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${entry.partOfSpeech} · ${entry.category.label}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.touch_app_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                'Tap card to flip',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.entry, required this.mastery});

  final WordEntry entry;
  final MasteryStatus mastery;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final example = entry.examples.isNotEmpty ? entry.examples.first : null;

    return Container(
      constraints: const BoxConstraints(minHeight: 290),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                entry.word,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              const Spacer(),
              MasteryPill(status: mastery),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            entry.plainEnglish,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            entry.definition,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (example != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '“${example.sentence}”',
                style: textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: entry.collocations
                .map(
                  (c) => Chip(
                    label: Text(c),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
