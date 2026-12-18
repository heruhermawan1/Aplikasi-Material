import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AdminAuthService {
  static FirebaseAuth get auth => FirebaseAuth.instance;

  static const _webClientId =
      '1041933901871-mkgpt34pce0m9ljnts7pvo1e5upq8l4g.apps.googleusercontent.com';

  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  static Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');
      return auth.signInWithPopup(provider);
    }
    final googleSignIn = GoogleSignIn(serverClientId: _webClientId);
    await googleSignIn.signOut();
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'ERROR_ABORTED_BY_USER',
        message: 'Login dibatalkan.',
      );
    }
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return auth.signInWithCredential(credential);
  }

  static Future<void> sendPasswordReset(String email) {
    return auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> signOut() async {
    if (!kIsWeb) {
      final g = GoogleSignIn(serverClientId: _webClientId);
      await g.signOut();
    }
    await auth.signOut();
  }

  static User? get currentUser => auth.currentUser;

  static String friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Akun tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah.';
      default:
        return 'Login gagal. Silakan coba lagi.';
    }
  }
}
