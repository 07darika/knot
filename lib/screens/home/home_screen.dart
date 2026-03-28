import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../config/app_constants.dart";
import "../../models/energy_listing.dart";
import "../../models/knot_user.dart";
import "../../services/listing_repository.dart";
import "../../services/location_service.dart";
import "../../utils/geo_utils.dart";
import "../../widgets/balance_cards.dart";
import "../../widgets/demand_alert_banner.dart";
import "../heatmap/heatmap_screen.dart";

/// Dashboard: balances, nearby activity alert, entry to heatmap.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});

  final KnotUser user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _radiusKm = AppConstants.radiusDefaultKm;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Hello, ${user.businessName}",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            user.businessType,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Text(
            "Balances",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          BalanceCards(user: user),
          const SizedBox(height: 24),
          Text(
            "Nearby marketplace radius (km)",
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            value: _radiusKm,
            min: AppConstants.radiusMinKm,
            max: AppConstants.radiusMaxKm,
            divisions: 10,
            label: "${_radiusKm.toStringAsFixed(0)} km",
            onChanged: (v) => setState(() => _radiusKm = v),
          ),
          Center(
            child: Chip(
              avatar: Icon(
                Icons.radar,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                "Searching within ${_radiusKm.toStringAsFixed(0)} km",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<EnergyListing>>(
            stream: context.read<ListingRepository>().watchActiveListings(),
            builder: (context, snap) {
              final all = snap.data ?? [];
              final lat = user.latitude;
              final lon = user.longitude;
              int nearby = 0;
              if (lat != null && lon != null) {
                for (final l in all) {
                  final d = distanceKm(lat, lon, l.latitude, l.longitude);
                  if (d <= _radiusKm) {
                    nearby++;
                  }
                }
              }
              String? alert;
              if (nearby >= 8) {
                alert = "High demand in your area — $nearby active listings within "
                    "${_radiusKm.toStringAsFixed(0)} km.";
              } else if (lat != null && nearby <= 2 && all.isNotEmpty) {
                alert = "Limited nearby supply — only $nearby listings within "
                    "${_radiusKm.toStringAsFixed(0)} km. Consider listing surplus credits.";
              }
              if (alert == null) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DemandAlertBanner(message: alert),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
          FilledButton.tonalIcon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HeatmapScreen(
                    user: user,
                    radiusKm: _radiusKm,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.map_outlined),
            label: const Text("Energy price heatmap"),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final pos = await context.read<LocationService>().getCurrentPosition();
              if (!context.mounted) {
                return;
              }
              if (pos == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Location permission or GPS is off."),
                  ),
                );
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Updated location: ${pos.latitude.toStringAsFixed(4)}, "
                    "${pos.longitude.toStringAsFixed(4)}",
                  ),
                ),
              );
            },
            icon: const Icon(Icons.my_location),
            label: const Text("Refresh GPS for alerts"),
          ),
        ],
      ),
    );
  }
}
