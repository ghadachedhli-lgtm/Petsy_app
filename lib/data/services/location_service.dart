import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationFailure { serviceDisabled, denied, deniedForever }

class LocationException implements Exception {
  final LocationFailure failure;
  final String message;
  LocationException(this.failure, this.message);
  @override
  String toString() => message;
}

class LocationResult {
  final LatLng center;
  final bool isFallback;

  const LocationResult({required this.center, required this.isFallback});
}

class LocationService {
  /// Default center: La Marsa, Tunis.
  static const defaultCenter = LatLng(36.8780, 10.3247);

  Future<bool> hasPermission() async {
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  /// Gets the current position, falling back to La Marsa, Tunis if GPS is off
  /// or permission is denied.
  Future<LocationResult> getPositionOrFallback() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(center: defaultCenter, isFallback: true);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(center: defaultCenter, isFallback: true);
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return LocationResult(
        center: LatLng(pos.latitude, pos.longitude),
        isFallback: false,
      );
    } catch (_) {
      return const LocationResult(center: defaultCenter, isFallback: true);
    }
  }

  /// Strict permission request used by the onboarding LocationScreen.
  Future<Position> requestAndGetPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException(
        LocationFailure.serviceDisabled,
        'Location services are turned off. Please enable GPS.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationException(
        LocationFailure.denied,
        'Location permission was denied.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
        LocationFailure.deniedForever,
        'Location permission is blocked. Enable it in the app settings.',
      );
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
