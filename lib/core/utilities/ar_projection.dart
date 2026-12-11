import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/device_orientation.dart';

class ARProjection {
  /// Maps Azimuth and Altitude of a celestial body to screen coordinates 
  /// based on device's current heading, pitch, and roll, and camera FOV.
  /// Returns null if the object is outside the current view bounds.
  static Offset? calculateScreenPosition({
    required double objectAzimuth,
    required double objectAltitude,
    required DeviceOrientation deviceOrientation,
    required Size screenSize,
    required double fovXDegrees, // Field of View Horizontal
    required double fovYDegrees, // Field of View Vertical
  }) {
    // 1. Calculate relative angular differences
    double dAz = objectAzimuth - deviceOrientation.heading;
    
    // Normalize dAz to -180 to 180
    if (dAz > 180.0) dAz -= 360.0;
    if (dAz < -180.0) dAz += 360.0;

    double dAlt = objectAltitude - deviceOrientation.pitch;

    // Optional: apply roll transformation (rotation around the z axis).
    // For simplicity, we assume roll is 0, but a robust app would rotate 
    // the (dAz, dAlt) vector by deviceOrientation.roll

    // If it's too far outside the FOV, we don't need to render it
    // Adding a buffer so things don't disappear exactly at the edge
    if (dAz.abs() > fovXDegrees / 1.5 || dAlt.abs() > fovYDegrees / 1.5) {
      return null;
    }

    // 2. Map angular differences to screen pixels
    // Center of screen is (0, 0) angular difference
    final center = Offset(screenSize.width / 2, screenSize.height / 2);

    // Pixels per degree
    double ppdX = screenSize.width / fovXDegrees;
    double ppdY = screenSize.height / fovYDegrees;

    // Note: positive dAz means the object is to the RIGHT of our heading.
    // positive dAlt means the object is ABOVE our pitch. (So y coordinate is subtracted)
    double x = center.dx + (dAz * ppdX);
    double y = center.dy - (dAlt * ppdY); // Screen Y goes down

    return Offset(x, y);
  }
}
