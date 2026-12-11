import 'dart:math' as math;
import 'package:flutter/material.dart';

class CoordinateConversions {
  /// Converts Azimuth and Altitude to 2D screen coordinates relative to a center point.
  /// Used for the Sky Map (Compass View).
  static Offset azAltToScreen(
    double azimuth,
    double altitude,
    double radius,
    Offset center,
  ) {
    // For a top-down sky map, Zenith (altitude 90) is at the center.
    // Horizon (altitude 0) is at the edge of the circle (radius).
    // Mapping altitude: 90 -> 0 (center), 0 -> radius
    
    // Check if below horizon (optional filtering based on use case)
    if (altitude < 0) {
      altitude = 0; // Or return null if we don't want to show it
    }

    // Distance from center is proportional to altitude
    double r = radius * (1.0 - (altitude / 90.0));
    
    // In math, 0 degrees is East, 90 is North. 
    // In azimuth, 0 is North, 90 is East. 
    // We adjust azimuth to standard math radians.
    // Also flutter Y axis is down.
    double azRad = (azimuth - 90) * (math.pi / 180.0);

    double x = center.dx + r * math.cos(azRad);
    double y = center.dy + r * math.sin(azRad);

    return Offset(x, y);
  }

  /// Calculates Angular Difference between two orientations.
  /// Used for Find Object mode.
  static double angularDifference(double currentAz, double currentAlt, double targetAz, double targetAlt) {
    // Simple Euclidean distance in angular space for small angles, 
    // or spherical cosine law for larger accuracy.
    double dAz = (currentAz - targetAz).abs();
    if (dAz > 180.0) {
      dAz = 360.0 - dAz;
    }
    double dAlt = (currentAlt - targetAlt).abs();
    
    return math.sqrt(dAz * dAz + dAlt * dAlt);
  }
}
