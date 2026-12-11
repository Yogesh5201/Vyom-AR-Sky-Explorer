class CelestialPosition {
  final double azimuth; // 0 = North, 90 = East, 180 = South, 270 = West
  final double altitude; // 0 = Horizon, 90 = Zenith, -90 = Nadir
  final double? distance; // AU or km depending on context
  final DateTime? riseTime;
  final DateTime? setTime;

  const CelestialPosition({
    required this.azimuth,
    required this.altitude,
    this.distance,
    this.riseTime,
    this.setTime,
  });

  bool get isVisible => altitude > 0;
  
  String get directionCompass {
    if (azimuth >= 337.5 || azimuth < 22.5) return 'N';
    if (azimuth >= 22.5 && azimuth < 67.5) return 'NE';
    if (azimuth >= 67.5 && azimuth < 112.5) return 'E';
    if (azimuth >= 112.5 && azimuth < 157.5) return 'SE';
    if (azimuth >= 157.5 && azimuth < 202.5) return 'S';
    if (azimuth >= 202.5 && azimuth < 247.5) return 'SW';
    if (azimuth >= 247.5 && azimuth < 292.5) return 'W';
    if (azimuth >= 292.5 && azimuth < 337.5) return 'NW';
    return '';
  }
}
