import 'dart:async';
import 'package:flutter/material.dart';
import '../domain/celestial_object.dart';
import '../domain/celestial_position.dart';
import '../domain/observer_location.dart';
import '../services/astronomy_service.dart';

class SkyStateProvider extends ChangeNotifier {
  final IAstronomyEngine _astronomyEngine;
  
  ObserverLocation? _location;
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  // Cached positions
  final Map<CelestialObject, CelestialPosition> _positions = {};

  // List of objects we want to track
  final List<CelestialObject> _trackedObjects = [
    CelestialObjects.sun,
    CelestialObjects.moon,
    ...CelestialObjects.planets,
    // A few bright stars for demonstration
    const CelestialObject(id: 'sirius', name: 'Sirius', type: CelestialType.star, rightAscension: 6.75, declination: -16.71, magnitude: -1.46),
    const CelestialObject(id: 'betelgeuse', name: 'Betelgeuse', type: CelestialType.star, rightAscension: 5.91, declination: 7.4, magnitude: 0.42),
    const CelestialObject(id: 'polaris', name: 'Polaris', type: CelestialType.star, rightAscension: 2.53, declination: 89.26, magnitude: 1.97),
  ];

  SkyStateProvider(this._astronomyEngine) {
    // Update sky every minute for astronomy calculations (expensive, no need for 60fps)
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _currentTime = DateTime.now();
      _recalculatePositions();
    });
  }

  void updateLocation(ObserverLocation location) {
    _location = location;
    _recalculatePositions();
  }

  void setCustomTime(DateTime time) {
    _currentTime = time;
    _recalculatePositions();
  }

  List<MapEntry<CelestialObject, CelestialPosition>> get visibleObjects {
    return _positions.entries.where((e) => e.value.isVisible).toList();
  }
  
  List<MapEntry<CelestialObject, CelestialPosition>> get allTrackedObjects {
    return _positions.entries.toList();
  }

  void _recalculatePositions() {
    if (_location == null) return;

    for (var obj in _trackedObjects) {
      try {
        final pos = _astronomyEngine.getPosition(obj, _location!, _currentTime);
        _positions[obj] = pos;
      } catch (e) {
        // Skip objects that fail calculation temporarily
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
