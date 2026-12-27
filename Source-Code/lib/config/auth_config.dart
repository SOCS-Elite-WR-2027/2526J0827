import 'package:shared_preferences/shared_preferences.dart';

class AuthConfig {
  static const _clientIdPrefKey = 'wordiva_google_web_client_id_v1';

  static const String dartDefineGoogleWebClientId =
      String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const String dartDefineFirebaseApiKey =
      String.fromEnvironment('FIREBASE_API_KEY');
  static const String dartDefineFirebaseAuthDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String dartDefineFirebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String dartDefineFirebaseAppId =
      String.fromEnvironment('FIREBASE_APP_ID');
  static const String dartDefineFirebaseMessagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String dartDefineFirebaseStorageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  static bool get hasFirebaseOptions =>
      dartDefineFirebaseApiKey.isNotEmpty &&
      dartDefineFirebaseProjectId.isNotEmpty &&
      dartDefineFirebaseAppId.isNotEmpty;

  static bool get hasCompileTimeGoogleClientId =>
      dartDefineGoogleWebClientId.isNotEmpty;

  static Future<String?> googleWebClientId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_clientIdPrefKey)?.trim() ?? '';
    if (saved.isNotEmpty) return saved;
    if (hasCompileTimeGoogleClientId) return dartDefineGoogleWebClientId;
    return null;
  }

  static Future<void> saveGoogleWebClientId(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final clean = value.trim();
    if (clean.isEmpty) {
      await prefs.remove(_clientIdPrefKey);
    } else {
      await prefs.setString(_clientIdPrefKey, clean);
    }
  }

  static Future<void> clearGoogleWebClientId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clientIdPrefKey);
  }
}
