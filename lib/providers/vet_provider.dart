import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../data/models/vet.dart';
import '../data/services/location_service.dart';
import '../data/services/places_service.dart';

enum VetStatus { idle, loading, ready, error }

class VetProvider extends ChangeNotifier {
  final LocationService _location;
  final PlacesService _places;
  VetProvider(this._location, this._places);

  VetStatus status = VetStatus.idle;
  Position? position;
  List<Vet> vets = [];
  String? error;
  LocationFailure? locationFailure;

  /// Gets the user position (asking permission if needed), then the nearby vets.
  Future<void> load() async {
    status = VetStatus.loading;
    error = null;
    locationFailure = null;
    notifyListeners();
    try {
      position = await _location.requestAndGetPosition();
      notifyListeners(); // the map can already show the user position
      vets = await _places.nearbyVets(lat: position!.latitude, lng: position!.longitude);
      status = VetStatus.ready;
    } on LocationException catch (e) {
      locationFailure = e.failure;
      error = e.message;
      status = VetStatus.error;
    } on PlacesException catch (e) {
      error = e.message;
      status = VetStatus.error;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      status = VetStatus.error;
    }
    notifyListeners();
  }
}
