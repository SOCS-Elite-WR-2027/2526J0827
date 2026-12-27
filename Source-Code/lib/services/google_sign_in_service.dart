import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:wordiva/config/auth_config.dart';
import 'package:wordiva/firebase_options.dart';
import 'package:wordiva/models/auth_user.dart';

enum GoogleAuthStatus { success, configMissing, cancelled, failed }

class GoogleAuthResult {
  const GoogleAuthResult({required this.status, this.user, this.message});

  final GoogleAuthStatus status;
  final AuthUser? user;
  final String? message;

  bool get isSuccess => status == GoogleAuthStatus.success && user != null;
}

class GoogleSignInService {
  GoogleSignInService({GoogleSignIn? googleSignIn, FirebaseAuth? firebaseAuth})
    : _googleSignInOverride = googleSignIn,
      _firebaseAuthOverride = firebaseAuth;

  final GoogleSignIn? _googleSignInOverride;
  final FirebaseAuth? _firebaseAuthOverride;
  GoogleSignIn? _googleSignIn;
  String? _configuredClientId;

  static Future<void> initializeFirebase() async {
    if (!AuthConfig.hasFirebaseOptions) return;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  GoogleSignIn _clientFor(String clientId) {
    final override = _googleSignInOverride;
    if (override != null) return override;
    if (_googleSignIn == null || _configuredClientId != clientId) {
      _configuredClientId = clientId;
      _googleSignIn = GoogleSignIn(
        scopes: const <String>['email', 'profile'],
        clientId: kIsWeb ? clientId : null,
        serverClientId: kIsWeb ? null : clientId,
      );
    }
    return _googleSignIn!;
  }

  Future<GoogleAuthResult> signIn() async {
    final clientId = await AuthConfig.googleWebClientId();
    if (clientId == null || clientId.isEmpty) {
      return const GoogleAuthResult(
        status: GoogleAuthStatus.configMissing,
        message:
            'Add your Google Web OAuth Client ID to enable Google Sign-In.',
      );
    }

    try {
      await initializeFirebase();
      final googleSignIn = _clientFor(clientId);
      final account = await googleSignIn.signIn();
      if (account == null) {
        return const GoogleAuthResult(status: GoogleAuthStatus.cancelled);
      }

      String? photoUrl = account.photoUrl;
      final firebaseAuth = _firebaseAuthOverride;
      if (firebaseAuth != null ||
          (AuthConfig.hasFirebaseOptions && Firebase.apps.isNotEmpty)) {
        final authentication = await account.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: authentication.accessToken,
          idToken: authentication.idToken,
        );
        final userCredential = await (firebaseAuth ?? FirebaseAuth.instance)
            .signInWithCredential(credential);
        photoUrl ??= userCredential.user?.photoURL;
      }

      final email = AuthUser.normalizeEmail(account.email);
      final name = account.displayName?.trim().isNotEmpty == true
          ? account.displayName!.trim()
          : email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ').trim();

      final user = AuthUser(
        name: name,
        email: email,
        passwordHash: '',
        createdAtIso: DateTime.now().toIso8601String(),
        provider: AuthProvider.google,
        photoUrl: photoUrl,
        googleId: account.id,
      );
      return GoogleAuthResult(status: GoogleAuthStatus.success, user: user);
    } on FirebaseAuthException catch (e) {
      return GoogleAuthResult(
        status: GoogleAuthStatus.failed,
        message: e.message ?? 'Google sign in failed (${e.code}).',
      );
    } catch (e) {
      return GoogleAuthResult(
        status: GoogleAuthStatus.failed,
        message: 'Google sign in could not be completed: $e',
      );
    }
  }

  Future<void> signOut() async {
    final firebaseAuth = _firebaseAuthOverride;
    if (firebaseAuth != null ||
        (AuthConfig.hasFirebaseOptions && Firebase.apps.isNotEmpty)) {
      try {
        await (firebaseAuth ?? FirebaseAuth.instance).signOut();
      } catch (_) {}
    }
    final googleSignIn = _googleSignInOverride ?? _googleSignIn;
    if (googleSignIn != null) {
      try {
        await googleSignIn.signOut();
      } catch (_) {}
    }
  }
}
