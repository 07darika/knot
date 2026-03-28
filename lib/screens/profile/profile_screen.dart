import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";

import "../../models/knot_user.dart";
import "../../services/auth_service.dart";
import "../../services/location_service.dart";
import "../auth/profile_setup_screen.dart";

String _maskedUid(String? uid) {
  if (uid == null || uid.isEmpty) return "—";
  if (uid.length <= 12) return "${uid.substring(0, 4)}…";
  return "${uid.substring(0, 6)}…${uid.substring(uid.length - 4)}";
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final KnotUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.store)),
            title: Text(user.businessName),
            subtitle: Text(
              user.phone.isEmpty
                  ? user.businessType
                  : "${user.businessType} · ${user.phone}",
            ),
          ),
          if (user.locationLabel != null)
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(user.locationLabel!),
            ),
          ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: Text(
              user.latitude != null && user.longitude != null
                  ? "${user.latitude!.toStringAsFixed(4)}, "
                      "${user.longitude!.toStringAsFixed(4)}"
                  : "Location not set",
            ),
            subtitle: const Text("GPS coordinates stored with your profile"),
          ),
          FilledButton.tonalIcon(
            onPressed: () async {
              final pos =
                  await context.read<LocationService>().getCurrentPosition();
              if (!context.mounted) {
                return;
              }
              if (pos == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Enable location permission / GPS."),
                  ),
                );
                return;
              }
              await FirebaseFirestore.instance
                  .collection("users")
                  .doc(user.uid)
                  .update({
                "latitude": pos.latitude,
                "longitude": pos.longitude,
              });
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Location updated.")),
                );
              }
            },
            icon: const Icon(Icons.my_location),
            label: const Text("Refresh GPS on profile"),
          ),
          const Divider(height: 32),
          ListTile(
            title: const Text("Edit business profile"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileSetupScreen(
                    uid: user.uid,
                    phone: user.phone,
                    existing: user,
                  ),
                ),
              );
            },
          ),
          ListTile(
            title: const Text("Top up INR wallet (demo)"),
            subtitle: const Text("Adds ₹25,000 for mock purchases"),
            trailing: const Icon(Icons.add_card),
            onTap: () async {
              await FirebaseFirestore.instance
                  .collection("users")
                  .doc(user.uid)
                  .update({
                "rupeeBalance": FieldValue.increment(25000),
              });
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Wallet topped up.")),
                );
              }
            },
          ),
          const Divider(height: 32),
          ListTile(
            title: const Text("Sign out"),
            leading: Icon(
              Icons.logout,
              color: Theme.of(context).colorScheme.error,
            ),
            onTap: () async {
              await context.read<AuthService>().signOut();
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            dense: true,
            leading: Icon(Icons.badge_outlined, size: 20, color: Theme.of(context).colorScheme.outline),
            title: Text(
              "Account ID",
              style: Theme.of(context).textTheme.labelSmall,
            ),
            subtitle: Text(
              _maskedUid(FirebaseAuth.instance.currentUser?.uid),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: "monospace",
                  ),
            ),
            trailing: Icon(Icons.copy, size: 18, color: Theme.of(context).colorScheme.outline),
            onTap: () async {
              final u = FirebaseAuth.instance.currentUser?.uid;
              if (u == null || !context.mounted) return;
              await Clipboard.setData(ClipboardData(text: u));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Full account ID copied")),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
