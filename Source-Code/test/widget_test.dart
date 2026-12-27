import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/app/wordiva_app.dart';
import 'package:wordiva/services/progress_storage.dart';
import 'package:wordiva/state/wordiva_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Wordiva launches to branded splash and home shell', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = WordivaController(storage: InMemoryProgressStorage());
    await controller.initialize();

    await tester.pumpWidget(WordivaApp(controller: controller));
    await tester.pump();

    expect(find.text('Wordiva'), findsWidgets);
    expect(find.text('Learn English. Speak with confidence.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('Speak'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });
}
