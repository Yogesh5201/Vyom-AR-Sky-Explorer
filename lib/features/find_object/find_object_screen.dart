import 'package:flutter/material.dart';
import '../../core/utilities/coordinate_conversions.dart';
import '../../domain/celestial_object.dart';
import '../../domain/celestial_position.dart';

class FindObjectScreen extends StatefulWidget {
  final CelestialObject targetObject;
  final CelestialPosition targetPosition;

  const FindObjectScreen({super.key, required this.targetObject, required this.targetPosition});

  @override
  State<FindObjectScreen> createState() => _FindObjectScreenState();
}

class _FindObjectScreenState extends State<FindObjectScreen> {
  // Mock current device orientation, these would be fed from SensorService
  double _currentHeading = 90.0;
  double _currentPitch = 20.0;

  @override
  Widget build(BuildContext context) {
    double dAz = widget.targetPosition.azimuth - _currentHeading;
    double dAlt = widget.targetPosition.altitude - _currentPitch;

    // Normalize dAz to -180 to 180
    if (dAz > 180) dAz -= 360;
    if (dAz < -180) dAz += 360;

    double angularDiff = CoordinateConversions.angularDifference(_currentHeading, _currentPitch, widget.targetPosition.azimuth, widget.targetPosition.altitude);
    bool isFound = angularDiff < 5.0; // 5 degrees tolerance

    return Scaffold(
      appBar: AppBar(
        title: Text('Find ${widget.targetObject.name}'),
        backgroundColor: Colors.transparent,
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: isFound 
            ? _buildFoundUI() 
            : _buildGuidanceUI(dAz, dAlt),
      ),
    );
  }

  Widget _buildFoundUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🎯', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 20),
        Text('${widget.targetObject.name.toUpperCase()} FOUND', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        const SizedBox(height: 10),
        Text('Azimuth: ${widget.targetPosition.azimuth.toStringAsFixed(1)}°'),
        Text('Altitude: ${widget.targetPosition.altitude.toStringAsFixed(1)}°'),
      ],
    );
  }

  Widget _buildGuidanceUI(double dAz, double dAlt) {
    String azDirection = dAz > 0 ? 'Rotate right →' : 'Rotate left ←';
    String altDirection = dAlt > 0 ? 'Tilt upward ↑' : 'Tilt downward ↓';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(azDirection, style: const TextStyle(fontSize: 24)),
        Text('${dAz.abs().toStringAsFixed(1)}°', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 40),
        Text(altDirection, style: const TextStyle(fontSize: 24)),
        Text('${dAlt.abs().toStringAsFixed(1)}°', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
