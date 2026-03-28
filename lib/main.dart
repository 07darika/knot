import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:flutter/foundation.dart" show kIsWeb;
import "package:flutter/material.dart";

import "firebase_options.dart";
import "providers/knot_providers.dart";
import "screens/auth/auth_gate.dart";
import "screens/firebase_setup_screen.dart";
import "theme/knot_theme.dart";

/// Set `true` when using [Firebase Emulator Suite](https://firebase.google.com/docs/emulator-suite)
/// so you can develop **without** creating Cloud Firestore (no billing).
///
/// Run: `firebase emulators:start --only auth,firestore` from the `knot/` folder, then:
/// `flutter run --dart-define=USE_FIREBASE_EMULATOR=true`
///
/// - **Android emulator:** default host `10.0.2.2` reaches your PC.
/// - **Chrome / web:** default host `localhost` (override with `FIREBASE_EMULATOR_HOST` if needed).
/// - **Physical phone:** use your PC LAN IP, e.g.
///   `--dart-define=FIREBASE_EMULATOR_HOST=192.168.1.42`
const bool _useFirebaseEmulator = bool.fromEnvironment(
  "USE_FIREBASE_EMULATOR",
  defaultValue: false,
);

const String _firebaseEmulatorHostEnv = String.fromEnvironment(
  "FIREBASE_EMULATOR_HOST",
  defaultValue: "",
);

/// Knot — energy entitlement marketplace (MSME India demo).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? firebaseError;
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    if (_useFirebaseEmulator) {
      final host = _firebaseEmulatorHostEnv.isNotEmpty
          ? _firebaseEmulatorHostEnv
          : (kIsWeb ? "localhost" : "10.0.2.2");
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    }
    firebaseReady = true;
  } catch (e, st) {
    firebaseError = e;
    assert(() {
      // ignore: avoid_print
      debugPrint("Firebase init failed: $e\n$st");
      return true;
    }());
  }

  runApp(
    KnotProviders.wrap(
      KnotApp(firebaseReady: firebaseReady, firebaseError: firebaseError),
    ),
  );
}

class KnotApp extends StatelessWidget {
  const KnotApp({
    super.key,
    required this.firebaseReady,
    this.firebaseError,
  });

  final bool firebaseReady;
  final Object? firebaseError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Knot",
      theme: KnotTheme.light(),
      // Cleaner demos / hackathon screenshots (Flutter debug ribbon).
      debugShowCheckedModeBanner: false,
      home: firebaseReady
          ? const AuthGate()
          : FirebaseSetupScreen(error: firebaseError),
    );
  }
}
