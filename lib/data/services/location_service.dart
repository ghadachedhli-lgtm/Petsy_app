import 'package:geolocator/geolocator.dart';

enum LocationFailure { serviceDisabled, denied, deniedForever }

class LocationException implements Exception {
  final LocationFailure failure;
  final String message;
  LocationException(this.failure, this.message);
  @override
  String toString() => message;
}

class LocationService {
  Future<bool> hasPermission() async {
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  /// Asks the OS permission (if needed) and returns the current position.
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
      throw LocationException(LocationFailure.denied, 'Location permission was denied.');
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
