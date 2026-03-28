// Synced with android/app/google-services.json for project hack-e5f34.
// Re-run `flutterfire configure` if you add iOS or change the Firebase app.
//
// ignore_for_file: lines_longer_than_80_chars

import "package:firebase_core/firebase_core.dart" show FirebaseOptions;
import "package:flutter/foundation.dart"
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError("DefaultFirebaseOptions not supported for this platform.");
    }
  }

  /// Register a **Web** app in Firebase Console → Project settings → **Add app** → Web,
  /// then paste the `appId` from the `firebaseConfig` object here (required for Chrome).
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAuYGq1KYLNaONZVwKvKdGjzSdMNMYYCgI",
    appId: "1:369468434065:web:bcf38c338f52d222184130",
    messagingSenderId: "369468434065",
    projectId: "hack-e5f34",
    authDomain: "hack-e5f34.firebaseapp.com",
    storageBucket: "hack-e5f34.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAuYGq1KYLNaONZVwKvKdGjzSdMNMYYCgI",
    appId: "1:369468434065:android:fd9c26d919fa6246184130",
    messagingSenderId: "369468434065",
    projectId: "hack-e5f34",
    storageBucket: "hack-e5f34.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "REPLACE_IOS_KEY",
    appId: "1:000000000000:ios:0000000000000000000000",
    messagingSenderId: "369468434065",
    projectId: "hack-e5f34",
    storageBucket: "hack-e5f34.firebasestorage.app",
    iosBundleId: "com.knot.energy.knot",
  );
}
