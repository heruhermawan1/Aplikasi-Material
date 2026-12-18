import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:matrial_shared/matrial_shared.dart';

class AuthService {
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static bool _firebaseReady = false;
  static bool get isFirebaseReady => _firebaseReady;
  static FirebaseOptions? _lastOptions;

  // Web client ID (client_type: 3) dari google-services.json
  static const _webClientId =
      '1041933901871-mkgpt34pce0m9ljnts7pvo1e5upq8l4g.apps.googleusercontent.com';

  static Future<void> initialize({FirebaseOptions? options}) async {
    _lastOptions = options ?? _lastOptions;
    try {
      await Firebase.initializeApp(
        options: _lastOptions,
      ).timeout(const Duration(seconds: 20));
      _firebaseReady = true;
    } catch (e) {
      // Jika sudah pernah terinisialisasi, anggap siap
      if (Firebase.apps.isNotEmpty) {
        _firebaseReady = true;
      } else {
        _firebaseReady = false;
        debugPrint('Firebase initialize error: $e');
      }
    }
  }

  static Future<bool> ensureInitialized() async {
    if (_firebaseReady || Firebase.apps.isNotEmpty) {
      _firebaseReady = true;
      await SharedProductStore.instance.initialize();
      await SharedOrderStore.instance.initialize();
      return true;
    }
    await initialize(options: _lastOptions);
    if (_firebaseReady) {
      await SharedProductStore.instance.initialize();
      await SharedOrderStore.instance.initialize();
    }
    return _firebaseReady;
  }

  // ── Validasi ───────────────────────────────────────────────────────────────

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(trimmed);
  }

  static bool isStrongPassword(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 8) return false;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(trimmed);
    final hasLower = RegExp(r'[a-z]').hasMatch(trimmed);
    final hasDigit = RegExp(r'[0-9]').hasMatch(trimmed);
    final hasSpecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(trimmed);
    return hasUpper && hasLower && hasDigit && hasSpecial;
  }

  // ── Pesan error ────────────────────────────────────────────────────────────

  static String friendlyMessageForFirebaseCode(
    String code, {
    bool isLogin = false,
    bool isGoogle = false,
  }) {
    switch (code) {
      case 'NOT_INITIALIZED':
        return 'Firebase belum dikonfigurasi.';
      case 'user-not-found':
        return 'Akun belum terdaftar. Silakan daftar dulu.';
      case 'wrong-password':
        return 'Password yang Anda masukkan salah.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar.';
      case 'ERROR_ABORTED_BY_USER':
        return isGoogle ? 'Login Google dibatalkan.' : 'Proses dibatalkan.';
      case 'popup-closed-by-user':
        return 'Popup Google ditutup sebelum login selesai.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login atau gunakan email lain.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan password yang lebih kuat.';
      case 'operation-not-allowed':
        return 'Metode login ini belum diaktifkan.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Silakan coba lagi.';
      case 'GOOGLE_SIGN_IN_FAILED':
        return 'Login Google gagal. Pastikan Firebase dan Google Sign-In sudah dikonfigurasi dengan benar.';
      default:
        return isLogin
            ? 'Login gagal. Silakan coba lagi.'
            : 'Pendaftaran gagal. Silakan coba lagi.';
    }
  }

  // ── Email / Password ───────────────────────────────────────────────────────

  static Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    if (!await ensureInitialized()) {
      throw FirebaseAuthException(
        code: 'NOT_INITIALIZED',
        message: 'Firebase belum dikonfigurasi.',
      );
    }
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await credential.user?.sendEmailVerification();
    return credential;
  }

  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!await ensureInitialized()) {
      throw FirebaseAuthException(
        code: 'NOT_INITIALIZED',
        message: 'Firebase belum dikonfigurasi.',
      );
    }
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────
  // Web  : pakai GoogleAuthProvider.signInWithPopup (tidak butuh plugin)
  // Android: pakai google_sign_in plugin seperti biasa

  static Future<UserCredential> signInWithGoogle() async {
    if (!await ensureInitialized()) {
      throw FirebaseAuthException(
        code: 'NOT_INITIALIZED',
        message: 'Firebase belum dikonfigurasi.',
      );
    }

    if (kIsWeb) {
      return _signInWithGoogleWeb();
    } else {
      return _signInWithGoogleAndroid();
    }
  }

  /// Google Sign-In untuk Web — pakai popup Firebase bawaan
  static Future<UserCredential> _signInWithGoogleWeb() async {
    try {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile')
        ..setCustomParameters({
          'client_id': _webClientId,
          'login_hint': 'user@example.com',
        });

      // signInWithPopup membuka jendela popup Google di browser
      return await auth.signInWithPopup(provider);
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'GOOGLE_SIGN_IN_FAILED',
        message: e.toString(),
      );
    }
  }

  /// Google Sign-In untuk Android — pakai plugin google_sign_in
  static Future<UserCredential> _signInWithGoogleAndroid() async {
    try {
      final googleSignIn = GoogleSignIn(serverClientId: _webClientId);
      await googleSignIn.signOut(); // paksa account picker muncul
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Login Google dibatalkan oleh pengguna.',
        );
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      return auth.signInWithCredential(credential);
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'GOOGLE_SIGN_IN_FAILED',
        message: e.toString(),
      );
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  static Future<bool> reloadCurrentUser() async {
    final user = auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return auth.currentUser?.emailVerified ?? false;
  }

  static Future<void> sendVerificationEmail() async {
    final user = auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  static Future<void> signOut() async {
    if (!kIsWeb) {
      final googleSignIn = GoogleSignIn(serverClientId: _webClientId);
      await googleSignIn.signOut();
    }
    await auth.signOut();
  }
}
