import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../config/app_constants.dart";
import "../../models/knot_user.dart";
import "../../services/location_service.dart";
import "../../services/user_repository.dart";

/// Collects MSME profile fields (or edits them later from Profile).
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.uid,
    required this.phone,
    this.existing,
  });

  final String uid;
  final String phone;
  final KnotUser? existing;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _businessName = TextEditingController();
  final _locationLabel = TextEditingController();
  String _type = AppConstants.businessTypes.first;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _businessName.text = e.businessName;
      _locationLabel.text = e.locationLabel ?? "";
      if (AppConstants.businessTypes.contains(e.businessType)) {
        _type = e.businessType;
      }
    }
  }

  @override
  void dispose() {
    _businessName.dispose();
    _locationLabel.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final name = _businessName.text.trim();
    if (name.isEmpty) {
      setState(() {
        _busy = false;
        _error = "Business name is required.";
      });
      return;
    }
    final loc = context.read<LocationService>();
    final repo = context.read<UserRepository>();
    final pos = await loc.getCurrentPosition();
    if (!context.mounted) {
      return;
    }
    final isNew = widget.existing == null;
    final starterTokens = isNew;
    final user = KnotUser(
      uid: widget.uid,
      phone: widget.phone,
      businessName: name,
      businessType: _type,
      locationLabel: _locationLabel.text.trim().isEmpty
          ? null
          : _locationLabel.text.trim(),
      latitude: pos?.latitude ?? widget.existing?.latitude,
      longitude: pos?.longitude ?? widget.existing?.longitude,
      lpgTokens: widget.existing?.lpgTokens ?? (starterTokens ? 12 : 0),
      solarCredits: widget.existing?.solarCredits ?? (starterTokens ? 20 : 0),
      batteryCredits:
          widget.existing?.batteryCredits ?? (starterTokens ? 8 : 0),
      rupeeBalance: widget.existing?.rupeeBalance ?? (starterTokens ? 50000 : 0),
      createdAt: widget.existing?.createdAt,
    );
    try {
      await repo.saveUser(user, isNew: isNew);
    } catch (e) {
      if (!context.mounted) {
        return;
      }
      setState(() {
        _error = e.toString();
        _busy = false;
      });
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your business")),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              "We use this to personalize the marketplace and geo alerts.",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _businessName,
              decoration: const InputDecoration(
                labelText: "Business name",
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _type, // ignore: deprecated_member_use
              items: AppConstants.businessTypes
                  .map(
                    (t) => DropdownMenuItem(value: t, child: Text(t)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
              decoration: const InputDecoration(
                labelText: "Business type",
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationLabel,
              decoration: const InputDecoration(
                labelText: "Location (optional)",
                hintText: "Industrial area, city",
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "GPS is requested to show listings within your radius and heatmaps.",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Save & enter Knot"),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => FirebaseAuth.instance.signOut(),
              child: const Text("Sign out"),
            ),
          ],
        ),
      ),
    );
  }
}
