class DeviceOrientation {
  final double heading; // 0 to 360 (Azimuth)
  final double pitch; // Altitude
  final double roll;
  final double accuracy; // Calibration accuracy

  const DeviceOrientation({
    required this.heading,
    required this.pitch,
    required this.roll,
    this.accuracy = 0.0,
  });
}

enum CalibrationState {
  highAccuracy,
  calibrationRecommended,
  magneticInterference
}
