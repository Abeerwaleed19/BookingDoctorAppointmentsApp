import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not configured for this app.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'This platform is not configured. Only Android is set up.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBNq2ZSDZuVkxysX0jNJS5iot5LSPLZlQU',
    appId: '1:799346109451:android:e506950fd40e0acb53ab0e',
    messagingSenderId: '799346109451',
    projectId: 'healthpal-78c55',
    storageBucket: 'healthpal-78c55.firebasestorage.app',
  );
}
