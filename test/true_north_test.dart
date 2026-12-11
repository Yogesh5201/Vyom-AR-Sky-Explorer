import 'package:flutter_test/flutter_test.dart';
import 'package:arsky/services/sensor_service.dart';

void main() {
  group('True North / Magnetic Declination Conventions', () {
    test('Positive declination shifts heading East', () {
      double magHeading = 90.0;
      double declination = 5.0;
      double trueHeading = magHeading + declination;
      
      expect(trueHeading, 95.0);
    });

    test('Negative declination shifts heading West', () {
      double magHeading = 0.0;
      double declination = -10.0;
      double trueHeading = magHeading + declination;
      
      if (trueHeading < 0) {
        trueHeading += 360.0;
      }
      
      expect(trueHeading, 350.0);
    });
  });
}
