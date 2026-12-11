import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arsky/core/utilities/coordinate_conversions.dart';
import 'package:arsky/core/utilities/ar_projection.dart';
import 'package:arsky/domain/device_orientation.dart';

void main() {
  group('Coordinate Transformations', () {
    test('Angular difference calculates shortest path', () {
      double diff1 = CoordinateConversions.angularDifference(350.0, 0.0, 10.0, 0.0);
      expect(diff1, closeTo(20.0, 0.1));

      double diff2 = CoordinateConversions.angularDifference(100.0, 10.0, 150.0, 20.0);
      expect(diff2, closeTo(50.99, 0.1));
    });

    test('AR Projection mapping returns correct offset', () {
      final orientation = DeviceOrientation(heading: 180.0, pitch: 45.0, roll: 0.0);
      const screenSize = Size(1080, 1920);
      const fovX = 60.0;
      const fovY = 80.0;

      final centerOffset = ARProjection.calculateScreenPosition(
        objectAzimuth: 180.0,
        objectAltitude: 45.0,
        deviceOrientation: orientation,
        screenSize: screenSize,
        fovXDegrees: fovX,
        fovYDegrees: fovY,
      );
      
      expect(centerOffset!.dx, 540.0);
      expect(centerOffset.dy, 960.0);

      final offsetRightUp = ARProjection.calculateScreenPosition(
        objectAzimuth: 190.0,
        objectAltitude: 55.0,
        deviceOrientation: orientation,
        screenSize: screenSize,
        fovXDegrees: fovX,
        fovYDegrees: fovY,
      );

      expect(offsetRightUp!.dx, 720.0);
      expect(offsetRightUp.dy, 720.0);
    });
  });
}
