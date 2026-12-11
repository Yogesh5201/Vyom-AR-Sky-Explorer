import 'dart:async';
import 'dart:math' as math;
import 'package:sensors_plus/sensors_plus.dart';
import '../domain/device_orientation.dart';
import '../domain/observer_location.dart';

class SensorService {
  final StreamController<DeviceOrientation> _orientationController = StreamController<DeviceOrientation>.broadcast();
  final StreamController<CalibrationState> _calibrationController = StreamController<CalibrationState>.broadcast();

  Stream<DeviceOrientation> get orientationStream => _orientationController.stream;
  Stream<CalibrationState> get calibrationStream => _calibrationController.stream;

  StreamSubscription? _magnetometerSub;
  StreamSubscription? _accelerometerSub;

  double _pitch = 0.0;
  double _roll = 0.0;
  double _heading = 0.0;

  double _magneticDeclination = 0.0;

  void startSensors(ObserverLocation? currentLocation) {
    if (currentLocation != null) {
      // Calculate approximate magnetic declination based on location
      _magneticDeclination = _calculateMagneticDeclination(
        currentLocation.latitude,
        currentLocation.longitude,
      );
    }

    _accelerometerSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      // Low pass filter for accelerometer
      const alpha = 0.8;
      
      // Pitch and roll calculations from accelerometer
      _pitch = (1 - alpha) * _pitch + alpha * math.atan2(event.y, math.sqrt(event.x * event.x + event.z * event.z));
      _roll = (1 - alpha) * _roll + alpha * math.atan2(-event.x, event.z);
      
      _emitOrientation();
    });

    _magnetometerSub = magnetometerEventStream().listen((MagnetometerEvent event) {
      // Heading calculation with pitch and roll compensation
      double mx = event.x;
      double my = event.y;
      double mz = event.z;

      // Tilt compensation
      double xH = mx * math.cos(_pitch) + mz * math.sin(_pitch);
      double yH = mx * math.sin(_roll) * math.sin(_pitch) + my * math.cos(_roll) - mz * math.sin(_roll) * math.cos(_pitch);

      double headingRad = math.atan2(yH, xH);
      double headingDeg = headingRad * (180.0 / math.pi);
      
      // True north correction
      headingDeg += _magneticDeclination;

      if (headingDeg < 0) {
        headingDeg += 360;
      }

      _heading = headingDeg;

      // Basic interference detection based on magnetic field strength
      double fieldStrength = math.sqrt(mx * mx + my * my + mz * mz);
      if (fieldStrength > 80.0 || fieldStrength < 20.0) {
        _calibrationController.add(CalibrationState.magneticInterference);
      } else {
        _calibrationController.add(CalibrationState.highAccuracy);
      }

      _emitOrientation();
    });
  }

  void stopSensors() {
    _magnetometerSub?.cancel();
    _accelerometerSub?.cancel();
  }

  void _emitOrientation() {
    _orientationController.add(DeviceOrientation(
      heading: _heading,
      pitch: _pitch * (180.0 / math.pi), // Convert to degrees
      roll: _roll * (180.0 / math.pi), // Convert to degrees
      accuracy: 1.0,
    ));
  }

  /// COORDINATE & SIGN CONVENTIONS:
  /// - Latitude: Positive North, Negative South.
  /// - Longitude: Positive East, Negative West.
  /// - Magnetic Heading: 0° to 360° clockwise from Magnetic North.
  /// - True Heading: 0° to 360° clockwise from True North.
  /// - Declination: Positive if Magnetic North is East of True North, Negative if West.
  /// 
  /// True Heading = Magnetic Heading + Declination
  double _calculateMagneticDeclination(double lat, double lng) {
    // In a production environment with an active Flutter setup, we would rely on 
    // the OS native sensor fusion (e.g., flutter_compass) which provides trueNorth.
    // 
    // Since we are implementing this manually here, we use a basic empirical 
    // approximation for declination based on typical global distribution if WMM data is absent.
    // (This is an extremely simplified polynomial for demonstration of the pipeline).
    // A proper implementation requires parsing the WMM.COF file provided by NOAA.
    
    // Simplistic mock equation to demonstrate sign convention application
    // Real implementation would use: `geomagnetism` package or native Android `GeomagneticField`
    double dec = (lng / 10.0) + (lat / 20.0); 
    
    // Clamp to realistic max declination bounds for safety (-30 to +30)
    if (dec > 30.0) dec = 30.0;
    if (dec < -30.0) dec = -30.0;
    
    return dec;
  }
}
