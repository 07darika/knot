import "dart:async";

import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../models/knot_user.dart";
import "../../providers/login_flow_notifier.dart";
import "../../services/auth_service.dart";
import "../../services/location_service.dart";
import "../../services/user_repository.dart";

/// Single-field sign-in: your name → anonymous Firebase user + Firestore profile.
class NameLoginScreen extends StatefulWidget {
  const NameLoginScreen({super.key});

  @override
  State<NameLoginScreen> createState() => _NameLoginScreenState();
}

class _NameLoginScreenState extends State<NameLoginScreen> {
  final _nameCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // After failure, the old screen is disposed — error is stored on [LoginFlowNotifier].
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final pending = context.read<LoginFlowNotifier>().takeSignInError();
      if (pending != null) {
        setState(() => _error = pending);
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = "Enter your name or business name.");
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final flow = context.read<LoginFlowNotifier>();
    final auth = context.read<AuthService>();
    final repo = context.read<UserRepository>();
    final loc = context.read<LocationService>();
    flow.setProvisioning(true);
    try {
      // After sign-in, this screen is disposed (AuthGate shows the spinner) —
      // do not `return` early on !mounted or Firestore never runs.
      final cred = await auth.signInAnonymouslyWithName(name).timeout(
        const Duration(seconds: 45),
        onTimeout: () => throw TimeoutException(
          "Could not reach Firebase Auth. If using emulators, run:\n"
          "firebase emulators:start --only auth,firestore\n"
          "and start the app with USE_FIREBASE_EMULATOR=true.",
        ),
      );
      final uid = cred.user!.uid;
      // GPS can hang; do not block account creation on location.
      final pos = await loc.getCurrentPosition().timeout(
        const Duration(seconds: 6),
        onTimeout: () => null,
      );
      final knotUser = KnotUser(
        uid: uid,
        phone: "",
        businessName: name,
        businessType: "Other",
        locationLabel: null,
        latitude: pos?.latitude,
        longitude: pos?.longitude,
        lpgTokens: 12,
        solarCredits: 20,
        batteryCredits: 8,
        rupeeBalance: 50000,
      );
      await repo.saveUser(knotUser, isNew: true).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw TimeoutException(
          "Could not save your profile (Firestore). "
          "Start the Firestore emulator or check network and security rules.",
        ),
      );
    } catch (e) {
      final msg = e.toString();
      // Name screen is often unmounted here — still record so the new screen can show it.
      flow.setSignInError(msg);
      try {
        await auth.signOut();
      } catch (_) {}
      if (mounted) {
        setState(() => _error = msg);
      }
    } finally {
      flow.setProvisioning(false);
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign in")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Knot",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                "Enter your name or business name to continue. "
                "No phone number or OTP.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: "Your name",
                  hintText: "e.g. Priya Mills",
                ),
                onSubmitted: (_) => _busy ? null : _continue(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: _busy ? null : _continue,
                child: _busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
