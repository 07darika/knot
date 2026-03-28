import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../config/app_constants.dart";
import "../../models/energy_listing.dart";
import "../../models/knot_user.dart";
import "../../services/listing_repository.dart";
import "../../widgets/listing_card.dart";
import "create_listing_screen.dart";
import "listing_detail_screen.dart";

/// Geo-filtered listings with radius control (10–20 km).
class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key, required this.user});

  final KnotUser user;

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  double _radiusKm = AppConstants.radiusDefaultKm;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final lat = user.latitude;
    final lon = user.longitude;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Marketplace"),
        actions: [
          IconButton(
            tooltip: "New listing",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CreateListingScreen(user: user),
                ),
              );
            },
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Show listings within ${_radiusKm.toStringAsFixed(0)} km",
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
                if (lat == null || lon == null)
                  Text(
                    "Set location in Profile (GPS) to filter by distance.",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<EnergyListing>>(
              stream: context.read<ListingRepository>().watchActiveListings(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting &&
                    !snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data ?? [];
                final filtered = list.where((l) {
                  if (lat == null || lon == null) {
                    return true;
                  }
                  final d = listingDistanceKm(
                    listing: l,
                    userLat: lat,
                    userLon: lon,
                  );
                  return d != null && d <= _radiusKm;
                }).toList();
                if (filtered.isEmpty) {
                  final scheme = Theme.of(context).colorScheme;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 72,
                            color: scheme.primary.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            lat == null
                                ? "No listings yet"
                                : "Nothing within ${_radiusKm.toStringAsFixed(0)} km",
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            lat == null
                                ? "Turn on location in Profile to filter by distance, "
                                    "or be the first to list surplus credits."
                                : "Widen the radius slider or publish a listing — "
                                    "MSMEs nearby can trade LPG, solar, and battery entitlements.",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CreateListingScreen(user: user),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: const Text("Create a listing"),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, unusedIndex) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final item = filtered[i];
                    final dist = listingDistanceKm(
                      listing: item,
                      userLat: lat,
                      userLon: lon,
                    );
                    return ListingCard(
                      listing: item,
                      distanceKm: dist,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ListingDetailScreen(
                              user: user,
                              listing: item,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CreateListingScreen(user: user),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Sell tokens"),
      ),
    );
  }
}
