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
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'W',
        style: TextStyle(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.54,
          height: 1,
        ),
      ),
    );
  }
}

