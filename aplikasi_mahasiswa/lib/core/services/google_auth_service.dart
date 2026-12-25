import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  GoogleAuthService._();
  static final GoogleAuthService instance = GoogleAuthService._();

  bool _initialized = false;

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      return await FirebaseAuth.instance.signInWithPopup(provider);
    }

    if (!_initialized) {
      await GoogleSignIn.instance.initialize();
      _initialized = true;
    }

    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    String? accessToken;
    try {
      final authz = await account.authorizationClient.authorizationForScopes(
        const ['email', 'profile'],
      );
      accessToken = authz?.accessToken;
    } catch (_) {}

    if (idToken == null && accessToken == null) {
      throw FirebaseAuthException(
        code: 'missing-google-auth-token',
        message: 'Token Google Sign-In tidak ditemukan. Pastikan SHA-1 & OAuth Client di Firebase sudah aktif.',
      );
    }

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: accessToken,
    );

    return await FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (!kIsWeb && _initialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
  }
}
