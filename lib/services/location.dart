import 'package:geolocator/geolocator.dart';

/// Best-effort current position, shared by the home city-scoping and the
/// express quick-book flow. Tries the last known fix first (instant), then a
/// coarse fresh fix with a short timeout. Returns null when location services
/// are off, permission is denied, or the fix times out — every caller treats
/// null as "location unavailable" and falls back accordingly.
Future<Position?> currentPosition() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    final last = await Geolocator.getLastKnownPosition();
    if (last != null) return last;
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 8),
      ),
    );
  } catch (_) {
    return null;
  }
}
