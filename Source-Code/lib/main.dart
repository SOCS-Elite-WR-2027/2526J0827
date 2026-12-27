import 'package:material_ui/material_ui.dart';
import 'package:wordiva/app/wordiva_app.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/hive_offline_store.dart';
import 'package:wordiva/state/wordiva_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final offlineStore = await HiveOfflineStore.open();
  DictionaryApiService.shared = DictionaryApiService(
    offlineCache: offlineStore.dictionaryCache,
  );
  final controller = WordivaController(storage: offlineStore.progressStorage);
  await controller.initialize();
  runApp(WordivaApp(controller: controller));
}
