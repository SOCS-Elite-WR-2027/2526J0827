import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/word_entry.dart';

/// Compact CEFR proficiency badge (B1, B2, C1, C2).
class CefrBadge extends StatelessWidget {
  const CefrBadge({
    super.key,
    required this.level,
    this.showTitle = false,
  });

  final CefrLevel level;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.wordivaPalette;
    final color = switch (level) {
      CefrLevel.b1 => palette.cefrB1,
      CefrLevel.b2 => palette.cefrB2,
      CefrLevel.c1 => palette.cefrC1,
      CefrLevel.c2 => palette.cefrC2,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Text(
        showTitle ? '${level.code} · ${level.title}' : level.code,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
      ),
    );
  }
}
