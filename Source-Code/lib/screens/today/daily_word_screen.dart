import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/pronunciation_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/live_dictionary_card.dart';
import 'package:wordiva/widgets/mastery_pill.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _shortDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';

/// Dedicated Daily Word experience with deterministic daily rotation,
/// day navigation, a 7-day archive, mastery actions, and live dictionary data.
class DailyWordScreen extends StatefulWidget {
  const DailyWordScreen({
    super.key,
    required this.controller,
    this.initialDate,
    this.dictionaryService,
  });

  final WordivaController controller;
  final DateTime? initialDate;
  final DictionaryApiService? dictionaryService;

  @override
  State<DailyWordScreen> createState() => _DailyWordScreenState();
}

class _DailyWordScreenState extends State<DailyWordScreen> {
  late DateTime _today;
  late DateTime _selectedDay;
  late WordEntry _entry;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selectedDay = widget.initialDate == null
        ? _today
        : DateTime(
            widget.initialDate!.year,
            widget.initialDate!.month,
            widget.initialDate!.day,
          );
    _entry = widget.controller.dailyWordFor(_selectedDay);
  }

  bool get _isToday =>
      _selectedDay.year == _today.year &&
      _selectedDay.month == _today.month &&
      _selectedDay.day == _today.day;

  void _selectDay(DateTime date) {
    setState(() {
      _selectedDay = date;
      _entry = widget.controller.dailyWordFor(date);
    });
  }

  void _shiftDay(int days) {
    final next = _selectedDay.add(Duration(days: days));
    if (next.isAfter(_today)) return;
    final earliest = _today.subtract(const Duration(days: 6));
    if (next.isBefore(earliest)) return;
    _selectDay(next);
  }

  Future<void> _speak() async {
    final spoken = await const PronunciationService().speak(_entry.word);
    if (!mounted) return;
    if (!spoken) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_entry.syllableText} · ${_entry.phonetic}')),
      );
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(
      ClipboardData(
        text: '${_entry.word} (${_entry.phonetic}): ${_entry.plainEnglish}',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "${_entry.word}" to clipboard')),
    );
  }

  Future<void> _markLearned() async {
    await widget.controller.reviewWord(_entry.id, MasteryStatus.mastered);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${_entry.word}" marked as mastered · +${MasteryStatus.mastered.xpValue} XP',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final textTheme = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;
        final archive = widget.controller.recentDailyWords(count: 7);
        final mastery = widget.controller.masteryOf(_entry.id);
        final bookmarked = widget.controller.isBookmarked(_entry.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Word'),
            actions: [
              IconButton(
                tooltip: bookmarked ? 'Remove bookmark' : 'Save word',
                onPressed: () => widget.controller.toggleBookmark(_entry.id),
                icon: Icon(
                  bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Copy daily word',
                onPressed: _copy,
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 420;
                      final title = Column(
                        children: [
                          Text(
                            _isToday
                                ? 'Today’s Word'
                                : 'Word for ${_shortDate(_selectedDay)}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            _shortDate(_selectedDay),
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      );
                      final controls = Row(
                        mainAxisAlignment: compact
                            ? MainAxisAlignment.spaceBetween
                            : MainAxisAlignment.end,
                        mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
                        children: [
                          IconButton.outlined(
                            tooltip: 'Previous day',
                            onPressed:
                                !_selectedDay
                                    .subtract(const Duration(days: 1))
                                    .isBefore(
                                      _today.subtract(const Duration(days: 6)),
                                    )
                                ? () => _shiftDay(-1)
                                : null,
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: 'Next day',
                            onPressed: _isToday ? null : () => _shiftDay(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                          if (!_isToday) ...[
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => _selectDay(_today),
                              child: const Text('Today'),
                            ),
                          ],
                        ],
                      );
                      if (compact) {
                        return Column(
                          children: [
                            title,
                            const SizedBox(height: 10),
                            controls,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: title),
                          const SizedBox(width: 12),
                          controls,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _DailyWordHero(
                    entry: _entry,
                    dateLabel: _shortDate(_selectedDay),
                    mastery: mastery,
                    onSpeak: _speak,
                    onCopy: _copy,
                    onMarkLearned: _markLearned,
                  ),
                  const SizedBox(height: 18),
                  Text('Last 7 Days', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: archive.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final (date, entry) = archive[index];
                        final selected = date == _selectedDay;
                        final learned =
                            widget.controller.masteryOf(entry.id) ==
                            MasteryStatus.mastered;
                        return SizedBox(
                          width: 126,
                          child: Card(
                            color: selected
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerLow,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _selectDay(date),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _shortDate(date),
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                                  color: selected
                                                      ? scheme
                                                            .onPrimaryContainer
                                                      : scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                        if (learned)
                                          Icon(
                                            Icons.check_circle_rounded,
                                            size: 14,
                                            color: selected
                                                ? scheme.onPrimaryContainer
                                                : scheme.primary,
                                          ),
                                      ],
                                    ),
                                    Text(
                                      entry.word,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? scheme.onPrimaryContainer
                                            : scheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final dictionaryCard = LiveDictionaryCard(
                        key: ValueKey('daily-${_entry.id}'),
                        word: _entry.word,
                        service: widget.dictionaryService,
                      );
                      final notesCard = _WordNotesCard(entry: _entry);

                      if (constraints.maxWidth < 860) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            dictionaryCard,
                            const SizedBox(height: 14),
                            notesCard,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: dictionaryCard),
                          const SizedBox(width: 14),
                          Expanded(child: notesCard),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DailyWordHero extends StatelessWidget {
  const _DailyWordHero({
    required this.entry,
    required this.dateLabel,
    required this.mastery,
    required this.onSpeak,
    required this.onCopy,
    required this.onMarkLearned,
  });

  final WordEntry entry;
  final String dateLabel;
  final MasteryStatus mastery;
  final VoidCallback onSpeak;
  final VoidCallback onCopy;
  final VoidCallback onMarkLearned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            scheme.secondaryContainer.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.wb_sunny_rounded,
                        size: 14,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'DAILY WORD · ${dateLabel.toUpperCase()}',
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                CefrBadge(level: entry.cefr),
                MasteryPill(status: mastery),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              entry.word,
              style: textTheme.headlineLarge?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${entry.phonetic} · ${entry.syllableText}',
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  entry.partOfSpeech,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              entry.plainEnglish,
              style: textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upgrade: “${entry.upgradeTo}”',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onSpeak,
                  icon: const Icon(Icons.volume_up_rounded, size: 18),
                  label: const Text('Pronounce'),
                ),
                FilledButton.tonal(
                  onPressed: mastery == MasteryStatus.mastered
                      ? null
                      : onMarkLearned,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        mastery == MasteryStatus.mastered
                            ? 'Mastered'
                            : 'Mark learned',
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WordNotesCard extends StatelessWidget {
  const _WordNotesCard({required this.entry});

  final WordEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wordiva Study Notes',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Definition',
              style: textTheme.labelLarge?.copyWith(color: scheme.primary),
            ),
            const SizedBox(height: 4),
            Text(entry.definition, style: textTheme.bodyMedium),
            const SizedBox(height: 14),
            Text(
              'Collocations',
              style: textTheme.labelLarge?.copyWith(color: scheme.primary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entry.collocations
                  .map(
                    (pair) => Chip(
                      label: Text(pair),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                entry.nuanceTip,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
