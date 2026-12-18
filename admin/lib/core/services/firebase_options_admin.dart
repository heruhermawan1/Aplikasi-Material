import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class AdminFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  // Gunakan Firebase config yang sama dengan app utama
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDYgBbTAeFZg5uDYndFaU-ymF8Lxrnlhys',
    appId: '1:1041933901871:android:9c9dab5ca49b94e4b9e6da',
    messagingSenderId: '1041933901871',
    projectId: 'material-839c5-1925e',
    storageBucket: 'material-839c5-1925e.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDYgBbTAeFZg5uDYndFaU-ymF8Lxrnlhys',
    appId: '1:1041933901871:web:aa9a5b085e2299a0b9e6da',
    messagingSenderId: '1041933901871',
    projectId: 'material-839c5-1925e',
    authDomain: 'material-839c5-1925e.firebaseapp.com',
    storageBucket: 'material-839c5-1925e.firebasestorage.app',
  );
}
