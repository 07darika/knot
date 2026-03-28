import "package:flutter/material.dart";

/// Shown when Firebase fails to start (usually missing real `google-services.json`).
class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Firebase setup")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            Text(
              "Knot could not initialize Firebase.",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (error != null)
              Text(
                error.toString(),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 24),
            const Text(
              "1. Create a Firebase project at https://console.firebase.google.com\n"
              "2. Add an Android app with package name: com.knot.energy.knot\n"
              "3. Download `google-services.json` and replace "
              "`android/app/google-services.json`\n"
              "4. Run `dart pub global activate flutterfire_cli` then "
              "`flutterfire configure` to regenerate `lib/firebase_options.dart`\n"
              "5. Enable Phone + Firestore in the Firebase console\n"
              "6. Hot restart the app",
            ),
          ],
        ),
      ),
    );
  }
}
