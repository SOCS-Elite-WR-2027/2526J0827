import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/communication_scenario.dart';
import 'package:wordiva/services/pronunciation_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';
import 'package:wordiva/widgets/cefr_badge.dart';
import 'package:wordiva/widgets/word_detail_sheet.dart';

/// Interactive scenario studio with dialogue walkthrough, tone register
/// comparison, turning-point coaching challenge, and speaking checklist.
class ScenarioDetailScreen extends StatefulWidget {
  const ScenarioDetailScreen({
    super.key,
    required this.controller,
    required this.scenario,
  });

  final WordivaController controller;
  final CommunicationScenario scenario;

  @override
  State<ScenarioDetailScreen> createState() => _ScenarioDetailScreenState();
}

class _ScenarioDetailScreenState extends State<ScenarioDetailScreen> {
  ToneRegister _selectedRegister = ToneRegister.diplomatic;
  int? _selectedOptionIndex;
  final Set<int> _checkedTips = <int>{};

  Future<void> _chooseResponse(int index) async {
    setState(() => _selectedOptionIndex = index);
    final chosen = widget.scenario.responseOptions[index];
    if (chosen.isRecommended) {
      await widget.controller.completeScenario(widget.scenario.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.wordivaPalette;
    final scenario = widget.scenario;

    final activeVariant = scenario.toneVariants.firstWhere(
      (variant) => variant.register == _selectedRegister,
      orElse: () => scenario.toneVariants.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(scenario.category.label),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CefrBadge(level: scenario.cefr),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(scenario.title, style: textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                scenario.situationBrief,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.42,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.psychology_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Core Principle',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            scenario.coachPrinciple,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('1. Model Dialogue', style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Tap any highlighted expression chip below a turn to inspect its nuance.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              ...scenario.dialogue.map(
                (turn) => _DialogueBubble(
                  turn: turn,
                  controller: widget.controller,
                ),
              ),
              const SizedBox(height: 22),
              Text('2. Tone Register Lab', style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'See how the exact same message shifts across social registers.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<ToneRegister>(
                showSelectedIcon: false,
                segments: ToneRegister.values
                    .map(
                      (r) => ButtonSegment(
                        value: r,
                        label: Text(r.label),
                      ),
                    )
                    .toList(),
                selected: {_selectedRegister},
                onSelectionChanged: (selection) {
                  setState(() => _selectedRegister = selection.first);
                },
              ),
              const SizedBox(height: 12),
              Card(
                color: scheme.surfaceContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            activeVariant.register.tagline,
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                          const Spacer(),
                          IconButton.filledTonal(
                            tooltip: 'Listen to phrasing',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => const PronunciationService()
                                .speak(activeVariant.phrase),
                            icon: const Icon(Icons.volume_up_rounded, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '“${activeVariant.phrase}”',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        activeVariant.whyItWorks,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _ToneMeter(
                              label: 'Warmth',
                              level: activeVariant.warmthLevel,
                              color: palette.success,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _ToneMeter(
                              label: 'Directness',
                              level: activeVariant.directnessLevel,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text('3. Turning-Point Response', style: textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                scenario.challengePrompt,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(scenario.responseOptions.length, (index) {
                final option = scenario.responseOptions[index];
                final isSelected = _selectedOptionIndex == index;
                final showFeedback = _selectedOptionIndex != null && isSelected;

                final borderColor = !isSelected
                    ? scheme.outlineVariant
                    : option.isRecommended
                        ? palette.success
                        : palette.warning;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: borderColor,
                        width: isSelected ? 1.8 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _chooseResponse(index),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    option.label,
                                    style: textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (isSelected)
                                  Icon(
                                    option.isRecommended
                                        ? Icons.check_circle_rounded
                                        : Icons.info_outline_rounded,
                                    color: option.isRecommended
                                        ? palette.success
                                        : palette.warning,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(option.text, style: textTheme.bodyMedium),
                            if (showFeedback) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: option.isRecommended
                                      ? palette.successContainer
                                      : palette.warningContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  option.feedback,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: option.isRecommended
                                        ? palette.onSuccessContainer
                                        : palette.onWarningContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 18),
              Text('4. Speak-Aloud Self-Check', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: List.generate(scenario.speakingChecklist.length, (i) {
                    final checked = _checkedTips.contains(i);
                    return CheckboxListTile(
                      value: checked,
                      onChanged: (val) {
                        setState(() {
                          if (val ?? false) {
                            _checkedTips.add(i);
                          } else {
                            _checkedTips.remove(i);
                          }
                        });
                      },
                      title: Text(scenario.speakingChecklist[i]),
                      controlAffinity: ListTileControlAffinity.leading,
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({
    required this.turn,
    required this.controller,
  });

  final DialogueTurn turn;
  final WordivaController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: turn.isUserSide ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: turn.isUserSide
                ? scheme.primaryContainer.withValues(alpha: 0.7)
                : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: turn.isUserSide
                  ? scheme.primary.withValues(alpha: 0.25)
                  : scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    turn.speaker,
                    style: textTheme.labelLarge?.copyWith(
                      color: turn.isUserSide
                          ? scheme.onPrimaryContainer
                          : scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Listen to line',
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        const PronunciationService().speak(turn.line),
                    icon: const Icon(Icons.volume_up_rounded, size: 16),
                  ),
                ],
              ),
              Text(
                turn.line,
                style: textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
              if (turn.highlightedWordIds.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: turn.highlightedWordIds.map((wordId) {
                    final entry = controller.findWordById(wordId);
                    if (entry == null) return const SizedBox.shrink();
                    return ActionChip(
                      avatar: const Icon(Icons.auto_stories_rounded, size: 15),
                      label: Text(entry.word),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showWordDetailSheet(
                        context: context,
                        controller: controller,
                        entry: entry,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ToneMeter extends StatelessWidget {
  const _ToneMeter({
    required this.label,
    required this.level,
    required this.color,
  });

  final String label;
  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ($level/5)',
          style: textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (index) {
            final active = index < level;
            return Expanded(
              child: Container(
                height: 6,
                margin: EdgeInsets.only(right: index < 4 ? 4 : 0),
                decoration: BoxDecoration(
                  color: active ? color : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
