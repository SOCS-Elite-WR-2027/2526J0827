import 'package:firebase_core/firebase_core.dart';
import 'package:wordiva/config/auth_config.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return FirebaseOptions(
      apiKey: AuthConfig.dartDefineFirebaseApiKey,
      appId: AuthConfig.dartDefineFirebaseAppId,
      messagingSenderId: AuthConfig.dartDefineFirebaseMessagingSenderId,
      projectId: AuthConfig.dartDefineFirebaseProjectId,
      authDomain: AuthConfig.dartDefineFirebaseAuthDomain,
      storageBucket: AuthConfig.dartDefineFirebaseStorageBucket,
    );
  }
}
