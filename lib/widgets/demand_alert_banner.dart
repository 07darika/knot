import "package:flutter/material.dart";

/// Bonus UX: contextual copy based on how many listings sit inside the radius.
class DemandAlertBanner extends StatelessWidget {
  const DemandAlertBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.secondaryContainer,
      child: ListTile(
        leading: Icon(Icons.notifications_active_outlined, color: scheme.onSecondaryContainer),
        title: Text(
          message,
          style: TextStyle(color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}
