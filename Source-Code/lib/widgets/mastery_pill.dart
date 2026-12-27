import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/word_entry.dart';

/// Displays a learner's spaced-repetition status for a vocabulary item.
class MasteryPill extends StatelessWidget {
  const MasteryPill({
    super.key,
    required this.status,
  });

  final MasteryStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.wordivaPalette;

    final (Color bg, Color fg, IconData icon) = switch (status) {
      MasteryStatus.unseen => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
          Icons.radio_button_unchecked_rounded,
        ),
      MasteryStatus.learning => (
          palette.warningContainer,
          palette.onWarningContainer,
          Icons.auto_awesome_rounded,
        ),
      MasteryStatus.familiar => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
          Icons.trending_up_rounded,
        ),
      MasteryStatus.mastered => (
          palette.successContainer,
          palette.onSuccessContainer,
          Icons.verified_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
