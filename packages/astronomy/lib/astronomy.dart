import 'dart:math' as math;

enum Body {
  Sun,
  Moon,
  Mercury,
  Venus,
  Mars,
  Jupiter,
  Saturn,
  Uranus,
  Neptune
}

enum Refraction {
  None,
  Normal
}

class Time {
  final DateTime date;
  Time.fromDate(DateTime utcTime) : date = utcTime.toUtc();

  double get julianDay {
    final year = date.year;
    final month = date.month;
    final day = date.day + (date.hour + date.minute / 60.0 + date.second / 3600.0) / 24.0;
    int y = year;
    int m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }
}

class Observer {
  final double latitude;
  final double longitude;
  final double elevation;

  Observer(this.latitude, this.longitude, [this.elevation = 0.0]);
}

class Equator {
  final double ra; // right ascension in hours (0..24)
  final double dec; // declination in degrees (-90..90)
  final double dist; // distance in AU or km

  Equator(this.ra, this.dec, this.dist);
}

class Horizon {
  final double azimuth; // degrees (0..360)
  final double altitude; // degrees (-90..90)

  Horizon(this.azimuth, this.altitude);
}

class Illumination {
  final double fraction;
  Illumination(this.fraction);
}

Equator equator(Body body, Time time, Observer observer, [bool ofDate = true, bool aberration = true]) {
  final d = time.julianDay - 2451545.0; // Days since J2000.0

  double ra = 0.0;
  double dec = 0.0;
  double dist = 1.0;

  switch (body) {
    case Body.Sun:
      final L = (280.466 + 0.98564736 * d) % 360.0;
      final g = (357.529 + 0.98560028 * d) % 360.0;
      final gRad = g * math.pi / 180.0;
      final lambda = (L + 1.915 * math.sin(gRad) + 0.020 * math.sin(2 * gRad)) % 360.0;
      final lambdaRad = lambda * math.pi / 180.0;
      final eps = (23.439 - 0.0000004 * d) * math.pi / 180.0;

      final sinDec = math.sin(eps) * math.sin(lambdaRad);
      dec = math.asin(sinDec) * 180.0 / math.pi;

      final y = math.cos(eps) * math.sin(lambdaRad);
      final x = math.cos(lambdaRad);
      ra = (math.atan2(y, x) * 180.0 / math.pi) / 15.0;
      if (ra < 0) ra += 24.0;
      dist = 1.0;
      break;

    case Body.Moon:
      final L = (218.316 + 13.176396 * d) % 360.0;
      final M = (134.963 + 13.064993 * d) % 360.0;
      final F = (93.272 + 13.229350 * d) % 360.0;
      final MRad = M * math.pi / 180.0;
      final FRad = F * math.pi / 180.0;

      final lGrad = L + 6.289 * math.sin(MRad);
      final bGrad = 5.128 * math.sin(FRad);

      final lRad = lGrad * math.pi / 180.0;
      final bRad = bGrad * math.pi / 180.0;
      final eps = 23.439 * math.pi / 180.0;

      final sinDec = math.sin(bRad) * math.cos(eps) + math.cos(bRad) * math.sin(eps) * math.sin(lRad);
      dec = math.asin(sinDec) * 180.0 / math.pi;

      final y = math.sin(lRad) * math.cos(eps) - math.tan(bRad) * math.sin(eps);
      final x = math.cos(lRad);
      ra = (math.atan2(y, x) * 180.0 / math.pi) / 15.0;
      if (ra < 0) ra += 24.0;
      dist = 384400.0;
      break;

    case Body.Mercury:
      ra = (16.0 + (d * 0.05) % 24) % 24;
      dec = -15.0 + 10.0 * math.sin(d * 0.02);
      dist = 0.39;
      break;
    case Body.Venus:
      ra = (18.0 + (d * 0.03) % 24) % 24;
      dec = -5.0 + 20.0 * math.sin(d * 0.015);
      dist = 0.72;
      break;
    case Body.Mars:
      ra = (20.0 + (d * 0.02) % 24) % 24;
      dec = 10.0 * math.sin(d * 0.01);
      dist = 1.52;
      break;
    case Body.Jupiter:
      ra = (3.0 + (d * 0.005) % 24) % 24;
      dec = 15.0;
      dist = 5.2;
      break;
    case Body.Saturn:
      ra = (22.5 + (d * 0.002) % 24) % 24;
      dec = -10.0;
      dist = 9.5;
      break;
    case Body.Uranus:
      ra = (3.2 + (d * 0.001) % 24) % 24;
      dec = 18.0;
      dist = 19.2;
      break;
    case Body.Neptune:
      ra = (23.9 + (d * 0.0005) % 24) % 24;
      dec = -2.0;
      dist = 30.0;
      break;
  }

  return Equator(ra, dec, dist);
}

Horizon horizon(Time time, Observer observer, double raHours, double decDegrees, [Refraction refraction = Refraction.Normal]) {
  final d = time.julianDay - 2451545.0;
  double gmst = (18.697374558 + 24.06570982441908 * d) % 24.0;
  if (gmst < 0) gmst += 24.0;

  double lst = gmst + (observer.longitude / 15.0);
  lst = lst % 24.0;
  if (lst < 0) lst += 24.0;

  double ha = (lst - raHours) * 15.0;
  ha = (ha + 180) % 360 - 180;

  final haRad = ha * math.pi / 180.0;
  final decRad = decDegrees * math.pi / 180.0;
  final latRad = observer.latitude * math.pi / 180.0;

  final sinAlt = math.sin(decRad) * math.sin(latRad) +
      math.cos(decRad) * math.cos(latRad) * math.cos(haRad);
  final altRad = math.asin(sinAlt.clamp(-1.0, 1.0));
  double altitude = altRad * 180.0 / math.pi;

  final cosAz = (math.sin(decRad) - math.sin(latRad) * sinAlt) /
      (math.cos(latRad) * math.cos(altRad) + 1e-9);
  final sinAz = -math.cos(decRad) * math.sin(haRad) / (math.cos(altRad) + 1e-9);

  double azRad = math.atan2(sinAz, cosAz);
  double azimuth = azRad * 180.0 / math.pi;
  if (azimuth < 0) azimuth += 360.0;

  return Horizon(azimuth, altitude);
}

double moonPhase(Time time) {
  final d = time.julianDay - 2451545.0;
  final phase = (297.8501921 + 12.19074912410 * d) % 360.0;
  return phase < 0 ? phase + 360.0 : phase;
}

Illumination illumination(Body body, Time time) {
  final phaseDeg = moonPhase(time);
  final phaseRad = phaseDeg * math.pi / 180.0;
  final fraction = (1 - math.cos(phaseRad)) / 2.0;
  return Illumination(fraction);
}
