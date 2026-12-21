import 'package:material_ui/material_ui.dart';

import 'app/wordiva_app.dart';
import 'services/local_storage_service.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(
    storage: SharedPreferencesStorageService(),
  );
  await controller.load();
  runApp(WordivaApp(controller: controller));
}
