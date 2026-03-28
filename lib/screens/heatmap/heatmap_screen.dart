import "dart:math" as math;
import "dart:ui" show lerpDouble;

import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../models/energy_listing.dart";
import "../../models/knot_user.dart";
import "../../services/listing_repository.dart";
import "../../utils/geo_utils.dart";

/// Bonus: simple “heatmap” — bubble intensity ~ price × quantity nearby.
class HeatmapScreen extends StatelessWidget {
  const HeatmapScreen({
    super.key,
    required this.user,
    required this.radiusKm,
  });

  final KnotUser user;
  final double radiusKm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Energy price heatmap"),
      ),
      body: StreamBuilder<List<EnergyListing>>(
        stream: context.read<ListingRepository>().watchActiveListings(),
        builder: (context, snap) {
          final all = snap.data ?? [];
          final lat = user.latitude;
          final lon = user.longitude;
          if (lat == null || lon == null) {
            return const Center(
              child: Text("Set your GPS in Profile to plot the heatmap."),
            );
          }
          final nearby = all.where((l) {
            final d = distanceKm(lat, lon, l.latitude, l.longitude);
            return d <= radiusKm;
          }).toList();
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "${nearby.length} listings within ${radiusKm.toStringAsFixed(0)} km. "
                  "Brighter blobs mean higher notional value (qty × price).",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: CustomPaint(
                      painter: _HeatmapPainter(
                        centerLat: lat,
                        centerLon: lon,
                        listings: nearby,
                        radiusKm: radiusKm,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.centerLat,
    required this.centerLon,
    required this.listings,
    required this.radiusKm,
  });

  final double centerLat;
  final double centerLon;
  final List<EnergyListing> listings;
  final double radiusKm;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRect(Offset.zero & size, bg);

    // Draw faint grid for readability
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Colors.white12;
    for (var i = 0; i < 6; i++) {
      final x = size.width * i / 5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      final y = size.height * i / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    double maxVal = 1;
    for (final l in listings) {
      maxVal = math.max(maxVal, l.quantity * l.pricePerUnit);
    }

    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = math.min(cx, cy) - 16;

    for (final l in listings) {
      // Approximate local ENU offsets in km (good enough for a demo heatmap).
      final dLatKm = (l.latitude - centerLat) * 111.0;
      final dLonKm = (l.longitude - centerLon) *
          111.0 *
          math.cos(centerLat * math.pi / 180.0);
      final nx = (dLonKm / radiusKm).clamp(-1.0, 1.0);
      final ny = (-dLatKm / radiusKm).clamp(-1.0, 1.0);
      final px = cx + nx * maxR;
      final py = cy + ny * maxR;
      final intensity = (l.quantity * l.pricePerUnit) / maxVal;
      final radius = lerpDouble(14, 48, intensity)!;
      final color = Color.lerp(
        Colors.tealAccent.withValues(alpha: 0.25),
        Colors.orangeAccent.withValues(alpha: 0.55),
        intensity,
      )!;
      final paint = Paint()..color = color;
      canvas.drawCircle(Offset(px, py), radius, paint);
    }

    final me = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx, cy), 6, me);
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return oldDelegate.listings != listings ||
        oldDelegate.radiusKm != radiusKm ||
        oldDelegate.centerLat != centerLat ||
        oldDelegate.centerLon != centerLon;
  }
}
