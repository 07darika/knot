/// Tunable marketplace behaviour (geo fence + UI defaults).
class AppConstants {
  AppConstants._();

  /// Minimum search radius (km).
  static const double radiusMinKm = 10;

  /// Maximum search radius (km).
  static const double radiusMaxKm = 20;

  /// Default radius shown on first launch.
  static const double radiusDefaultKm = 15;

  /// MSME verticals — extend as needed.
  static const List<String> businessTypes = [
    "Hotel",
    "Textile",
    "Ceramic",
    "Food processing",
    "Pharma",
    "Engineering",
    "Other",
  ];
}
