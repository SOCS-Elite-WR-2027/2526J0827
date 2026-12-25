import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

const String kFirebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const String kFirebaseAuthDomain = String.fromEnvironment(
  'FIREBASE_AUTH_DOMAIN',
);
const String kFirebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const String kFirebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const String kFirebaseStorageBucket = String.fromEnvironment(
  'FIREBASE_STORAGE_BUCKET',
);
const String kFirebaseMessagingSenderId = String.fromEnvironment(
  'FIREBASE_MESSAGING_SENDER_ID',
);
const String kGoogleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: kFirebaseApiKey,
    appId: kFirebaseAppId,
    messagingSenderId: kFirebaseMessagingSenderId,
    projectId: kFirebaseProjectId,
    authDomain: kFirebaseAuthDomain,
    storageBucket: kFirebaseStorageBucket,
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: kFirebaseApiKey,
    appId: kFirebaseAppId,
    messagingSenderId: kFirebaseMessagingSenderId,
    projectId: kFirebaseProjectId,
    storageBucket: kFirebaseStorageBucket,
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: kFirebaseApiKey,
    appId: kFirebaseAppId,
    messagingSenderId: kFirebaseMessagingSenderId,
    projectId: kFirebaseProjectId,
    storageBucket: kFirebaseStorageBucket,
    iosBundleId: 'com.wordiva.wordiva',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: kFirebaseApiKey,
    appId: kFirebaseAppId,
    messagingSenderId: kFirebaseMessagingSenderId,
    projectId: kFirebaseProjectId,
    storageBucket: kFirebaseStorageBucket,
    iosBundleId: 'com.wordiva.wordiva',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: kFirebaseApiKey,
    appId: kFirebaseAppId,
    messagingSenderId: kFirebaseMessagingSenderId,
    projectId: kFirebaseProjectId,
    storageBucket: kFirebaseStorageBucket,
  );

  static bool get isConfigured =>
      kFirebaseApiKey.isNotEmpty &&
      kFirebaseAuthDomain.isNotEmpty &&
      kFirebaseProjectId.isNotEmpty &&
      kFirebaseAppId.isNotEmpty;
}
