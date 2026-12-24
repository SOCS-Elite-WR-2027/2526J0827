import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/services/progress_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('accumulates quiz scores and completion count', () async {
    final storage = ProgressStorage();
    await storage.recordQuiz(score: 4, total: 6);
    await storage.recordQuiz(score: 3, total: 5);

    expect(await storage.load(), {'score': 7, 'total': 11, 'practice': 2});
  });
}
