import "package:flutter/material.dart";

import "../models/knot_user.dart";

/// Dashboard / wallet summary tiles for the three token buckets.
class BalanceCards extends StatelessWidget {
  const BalanceCards({super.key, required this.user});

  final KnotUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tile(
          title: "LPG Tokens",
          value: user.lpgTokens.toStringAsFixed(1),
          icon: Icons.local_fire_department_outlined,
          color: scheme.tertiary,
        ),
        const SizedBox(height: 8),
        _Tile(
          title: "Solar Credits",
          value: user.solarCredits.toStringAsFixed(1),
          icon: Icons.solar_power_outlined,
          color: scheme.primary,
        ),
        const SizedBox(height: 8),
        _Tile(
          title: "Battery Credits",
          value: user.batteryCredits.toStringAsFixed(1),
          icon: Icons.battery_charging_full_outlined,
          color: scheme.secondary,
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          foregroundColor: color,
          child: Icon(icon),
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}
