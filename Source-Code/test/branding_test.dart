import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/widgets/wordiva_logo.dart';

void main() {
  test('Wordiva brand colors match the web theme and splash gradient', () {
    expect(WordivaTheme.seedColor, const Color(0xFF4C3FD1));
    expect(WordivaTheme.brandPrimary, WordivaTheme.seedColor);
    expect(WordivaTheme.brandSecondary, const Color(0xFF7C5CFF));
    expect(WordivaTheme.brandAccent, const Color(0xFFFFC857));
    expect(WordivaTheme.brandDarkTop, const Color(0xFF1E1740));
    expect(WordivaTheme.logoAsset, 'assets/branding/wordiva_logo.png');
  });

  testWidgets('WordivaLogo renders the packaged logo asset', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: WordivaLogo(size: 72))),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/branding/wordiva_logo.png',
    );
  });
}
