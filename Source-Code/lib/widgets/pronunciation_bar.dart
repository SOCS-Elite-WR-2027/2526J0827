import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/word_entry.dart';
import 'package:wordiva/services/pronunciation_service.dart';

/// Interactive pronunciation strip with IPA, normal/slow playback triggers,
/// and an animated syllable-stress cadence guide.
class PronunciationBar extends StatefulWidget {
  const PronunciationBar({
    super.key,
    required this.entry,
    this.pronunciationService = const PronunciationService(),
  });

  final WordEntry entry;
  final PronunciationService pronunciationService;

  @override
  State<PronunciationBar> createState() => _PronunciationBarState();
}

class _PronunciationBarState extends State<PronunciationBar> {
  int? _activeSyllableIndex;
  Timer? _cadenceTimer;

  @override
  void dispose() {
    _cadenceTimer?.cancel();
    super.dispose();
  }

  Future<void> _play({required bool slow}) async {
    _cadenceTimer?.cancel();
    final spoken = await widget.pronunciationService.speak(
      widget.entry.word,
      slow: slow,
    );

    final syllables = widget.entry.syllables;
    if (syllables.isEmpty) return;

    var step = 0;
    setState(() => _activeSyllableIndex = 0);

    final stepMs = slow ? 420 : 260;
    _cadenceTimer = Timer.periodic(Duration(milliseconds: stepMs), (timer) {
      step++;
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (step >= syllables.length) {
        timer.cancel();
        setState(() => _activeSyllableIndex = null);
      } else {
        setState(() => _activeSyllableIndex = step);
      }
    });

    if (!spoken && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(
              'Stress "${widget.entry.syllables[widget.entry.stressedSyllableIndex].toUpperCase()}" · ${widget.entry.phonetic}',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.phonetic,
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Highlighted syllable marks primary stress',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _play(slow: false),
                icon: const Icon(Icons.volume_up_rounded, size: 18),
                label: const Text('Listen'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _play(slow: true),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                child: const Text('0.75×'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(widget.entry.syllables.length, (index) {
              final syllable = widget.entry.syllables[index];
              final isStressed = index == widget.entry.stressedSyllableIndex;
              final isPulse = _activeSyllableIndex == index;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isPulse
                      ? scheme.primary
                      : isStressed
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isPulse || isStressed
                        ? scheme.primary
                        : scheme.outlineVariant,
                  ),
                ),
                child: Text(
                  isStressed ? syllable.toUpperCase() : syllable,
                  style: textTheme.labelLarge?.copyWith(
                    color: isPulse
                        ? scheme.onPrimary
                        : isStressed
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                    fontWeight:
                        isStressed ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
