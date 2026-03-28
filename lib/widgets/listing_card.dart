import "package:flutter/material.dart";

import "../models/energy_listing.dart";
import "../utils/geo_utils.dart";

class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    this.distanceKm,
    required this.onTap,
  });

  final EnergyListing listing;
  final double? distanceKm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dist = distanceKm;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      listing.sellerBusinessName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  Chip(
                    label: Text(listing.tokenType.label),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: scheme.primaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "${listing.quantity.toStringAsFixed(1)} units @ "
                "₹${listing.pricePerUnit.toStringAsFixed(0)} / unit",
              ),
              Text(
                "Total ₹${listing.totalRupees.toStringAsFixed(0)}",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (dist != null) ...[
                const SizedBox(height: 8),
                Text(
                  "${dist.toStringAsFixed(1)} km away",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (listing.locationLabel != null &&
                  listing.locationLabel!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  listing.locationLabel!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Computes distance label for a listing relative to the user.
double? listingDistanceKm({
  required EnergyListing listing,
  required double? userLat,
  required double? userLon,
}) {
  if (userLat == null || userLon == null) {
    return null;
  }
  return distanceKm(userLat, userLon, listing.latitude, listing.longitude);
}
