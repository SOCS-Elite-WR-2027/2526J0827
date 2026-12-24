import 'package:material_ui/material_ui.dart';

class WordivaMark extends StatelessWidget {
  const WordivaMark({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: Image.asset(
        'assets/images/wordiva.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: scheme.primary,
          child: Center(
            child: Text(
              'W',
              style: TextStyle(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.54,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

