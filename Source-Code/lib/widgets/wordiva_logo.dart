import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';

/// Displays the packaged Wordiva brand icon.
class WordivaLogo extends StatelessWidget {
  const WordivaLogo({super.key, this.size = 36, this.fallbackColor});

  final double size;
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      WordivaTheme.logoAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        Icons.auto_stories_rounded,
        size: size * 0.62,
        color: fallbackColor ?? Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
