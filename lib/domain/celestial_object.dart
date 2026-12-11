enum CelestialType { sun, moon, planet, star, constellation }

class CelestialObject {
  final String id;
  final String name;
  final CelestialType type;
  final double? rightAscension; // RA in hours (optional if it's sun/moon/planet as it's calculated dynamically)
  final double? declination; // Dec in degrees (optional for same reason)
  final double? magnitude;
  final String? constellation;

  const CelestialObject({
    required this.id,
    required this.name,
    required this.type,
    this.rightAscension,
    this.declination,
    this.magnitude,
    this.constellation,
  });
}

// Pre-defined celestial bodies
class CelestialObjects {
  static const sun = CelestialObject(id: 'sun', name: 'Sun', type: CelestialType.sun, magnitude: -26.74);
  static const moon = CelestialObject(id: 'moon', name: 'Moon', type: CelestialType.moon);
  static const mercury = CelestialObject(id: 'mercury', name: 'Mercury', type: CelestialType.planet);
  static const venus = CelestialObject(id: 'venus', name: 'Venus', type: CelestialType.planet);
  static const mars = CelestialObject(id: 'mars', name: 'Mars', type: CelestialType.planet);
  static const jupiter = CelestialObject(id: 'jupiter', name: 'Jupiter', type: CelestialType.planet);
  static const saturn = CelestialObject(id: 'saturn', name: 'Saturn', type: CelestialType.planet);
  static const uranus = CelestialObject(id: 'uranus', name: 'Uranus', type: CelestialType.planet);
  static const neptune = CelestialObject(id: 'neptune', name: 'Neptune', type: CelestialType.planet);
  
  static const List<CelestialObject> planets = [
    mercury, venus, mars, jupiter, saturn, uranus, neptune
  ];
}
