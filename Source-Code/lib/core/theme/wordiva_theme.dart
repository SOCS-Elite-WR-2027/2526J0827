import 'package:material_ui/material_ui.dart';

/// Custom semantic colors that complement Material 3's [ColorScheme]
/// for learning feedback, mastery tiers, CEFR badges, and streaks.
@immutable
class WordivaPalette extends ThemeExtension<WordivaPalette> {
  const WordivaPalette({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.streak,
    required this.streakContainer,
    required this.onStreakContainer,
    required this.cefrB1,
    required this.cefrB2,
    required this.cefrC1,
    required this.cefrC2,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color streak;
  final Color streakContainer;
  final Color onStreakContainer;
  final Color cefrB1;
  final Color cefrB2;
  final Color cefrC1;
  final Color cefrC2;

  static const light = WordivaPalette(
    success: Color(0xFF147A53),
    successContainer: Color(0xFFD5F5E5),
    onSuccessContainer: Color(0xFF073B26),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF0D8),
    onWarningContainer: Color(0xFF4A2000),
    streak: Color(0xFFD9480F),
    streakContainer: Color(0xFFFFE4D6),
    onStreakContainer: Color(0xFF541600),
    cefrB1: Color(0xFF0D7C73),
    cefrB2: Color(0xFF4C3FD1),
    cefrC1: Color(0xFF8B3FD9),
    cefrC2: Color(0xFFB3326E),
  );

  static const dark = WordivaPalette(
    success: Color(0xFF6EE7B7),
    successContainer: Color(0xFF0F4430),
    onSuccessContainer: Color(0xFFC4FBE0),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF4B2E04),
    onWarningContainer: Color(0xFFFFE9B3),
    streak: Color(0xFFFF8A5C),
    streakContainer: Color(0xFF591D08),
    onStreakContainer: Color(0xFFFFD8C8),
    cefrB1: Color(0xFF5EEAD4),
    cefrB2: Color(0xFFB4AAFF),
    cefrC1: Color(0xFFD2ADFF),
    cefrC2: Color(0xFFF994C2),
  );

  @override
  WordivaPalette copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? streak,
    Color? streakContainer,
    Color? onStreakContainer,
    Color? cefrB1,
    Color? cefrB2,
    Color? cefrC1,
    Color? cefrC2,
  }) {
    return WordivaPalette(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      streak: streak ?? this.streak,
      streakContainer: streakContainer ?? this.streakContainer,
      onStreakContainer: onStreakContainer ?? this.onStreakContainer,
      cefrB1: cefrB1 ?? this.cefrB1,
      cefrB2: cefrB2 ?? this.cefrB2,
      cefrC1: cefrC1 ?? this.cefrC1,
      cefrC2: cefrC2 ?? this.cefrC2,
    );
  }

  @override
  WordivaPalette lerp(ThemeExtension<WordivaPalette>? other, double t) {
    if (other is! WordivaPalette) return this;
    return WordivaPalette(
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      streak: Color.lerp(streak, other.streak, t)!,
      streakContainer: Color.lerp(streakContainer, other.streakContainer, t)!,
      onStreakContainer:
          Color.lerp(onStreakContainer, other.onStreakContainer, t)!,
      cefrB1: Color.lerp(cefrB1, other.cefrB1, t)!,
      cefrB2: Color.lerp(cefrB2, other.cefrB2, t)!,
      cefrC1: Color.lerp(cefrC1, other.cefrC1, t)!,
      cefrC2: Color.lerp(cefrC2, other.cefrC2, t)!,
    );
  }
}

/// Centralized Material 3 theme builder for Wordiva (light and dark).
class WordivaTheme {
  static const Color seedColor = Color(0xFF4C3FD1);
  static const Color brandPrimary = seedColor;
  static const Color brandSecondary = Color(0xFF7C5CFF);
  static const Color brandAccent = Color(0xFFFFC857);
  static const Color brandBlue = brandPrimary;
  static const Color brandBlueLight = brandSecondary;
  static const Color brandDarkTop = Color(0xFF1E1740);
  static const Color brandDarkBottom = Color(0xFF3A2A7A);
  static const Color brandSplashSurface = Color(0xFFF3F1FF);
  static const String logoAsset = 'assets/branding/wordiva_logo.png';

  static ThemeData light() => _buildTheme(Brightness.light);

  static ThemeData dark() => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );

    final baseTextTheme = Typography.material2021().black;
    final darkTextTheme = Typography.material2021().white;
    final textTheme = (isLight ? baseTextTheme : darkTextTheme).copyWith(
      headlineLarge: (isLight ? baseTextTheme : darkTextTheme)
          .headlineLarge
          ?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
      headlineMedium: (isLight ? baseTextTheme : darkTextTheme)
          .headlineMedium
          ?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
      headlineSmall: (isLight ? baseTextTheme : darkTextTheme)
          .headlineSmall
          ?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
      titleLarge:
          (isLight ? baseTextTheme : darkTextTheme).titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
      titleMedium:
          (isLight ? baseTextTheme : darkTextTheme).titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
      labelLarge:
          (isLight ? baseTextTheme : darkTextTheme).labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surfaceContainerLowest,
      extensions: [
        isLight ? WordivaPalette.light : WordivaPalette.dark,
      ],
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surfaceContainerLowest,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          visualDensity: VisualDensity.standard,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          visualDensity: VisualDensity.standard,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          visualDensity: VisualDensity.standard,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          visualDensity: VisualDensity.standard,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

/// Convenience accessor for [WordivaPalette] from any [BuildContext].
extension WordivaThemeX on BuildContext {
  WordivaPalette get wordivaPalette =>
      Theme.of(this).extension<WordivaPalette>() ?? WordivaPalette.light;
}
