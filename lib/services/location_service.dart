import 'package:geolocator/geolocator.dart';
import '../domain/observer_location.dart';

class LocationService {
  ObserverLocation? _currentLocation;
  
  ObserverLocation? get currentLocation => _currentLocation;

  Future<bool> requestPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<ObserverLocation?> fetchCurrentLocation() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) return null;

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    _currentLocation = ObserverLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      elevation: position.altitude,
    );

    return _currentLocation;
  }

  // Fallback for manual location
  void setManualLocation(double lat, double lng, [double elevation = 0.0]) {
    _currentLocation = ObserverLocation(
      latitude: lat,
      longitude: lng,
      elevation: elevation,
    );
  }
}
