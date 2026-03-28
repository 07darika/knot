import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../models/knot_user.dart";
import "../../providers/login_flow_notifier.dart";
import "../../services/auth_service.dart";
import "../../services/user_repository.dart";
import "name_login_screen.dart";
import "profile_setup_screen.dart";
import "../shell/main_shell.dart";

/// Routes between login, profile completion, and the main shell.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final users = context.read<UserRepository>();
    final flow = context.watch<LoginFlowNotifier>();

    if (flow.provisioning) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Setting up your account…"),
            ],
          ),
        ),
      );
    }

    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snap) {
        final user = snap.data;
        if (user == null) {
          return const NameLoginScreen();
        }
        final phone = user.phoneNumber ?? "";
        return StreamBuilder<KnotUser?>(
          stream: users.watchUser(user.uid),
          builder: (context, uSnap) {
            if (uSnap.connectionState == ConnectionState.waiting &&
                uSnap.data == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final ku = uSnap.data;
            if (ku == null || !ku.profileComplete) {
              return ProfileSetupScreen(
                uid: user.uid,
                phone: phone,
                existing: ku,
              );
            }
            return MainShell(uid: user.uid);
          },
        );
      },
    );
  }
}
