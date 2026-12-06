/// Pass the key at run time:
///   flutter run --dart-define=MAPS_API_KEY=YOUR_KEY
/// (the same key must also be set in AndroidManifest.xml / AppDelegate.swift
/// for the map tiles, see README).
class AppConfig {
  static const mapsApiKey = String.fromEnvironment('MAPS_API_KEY');
}
