import "package:geolocator/geolocator.dart";

/// Wraps Geolocator with friendly errors for beginners.
class LocationService {
  /// Ensures permission + services, then returns current position (or null).
  Future<Position?> getCurrentPosition() async {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) {
      return null;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return null;
    }
    return Geolocator.getCurrentPosition();
  }
}
