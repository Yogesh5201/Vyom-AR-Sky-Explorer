import 'package:astronomy/astronomy.dart' as astro;
import '../domain/celestial_object.dart';
import '../domain/celestial_position.dart';
import '../domain/observer_location.dart';

abstract class IAstronomyEngine {
  CelestialPosition getPosition(CelestialObject object, ObserverLocation location, DateTime time);
  Map<String, dynamic> getMoonPhase(DateTime time);
}

class AstronomyService implements IAstronomyEngine {
  @override
  CelestialPosition getPosition(CelestialObject object, ObserverLocation location, DateTime time) {
    // astronomy package expects time in UTC
    final astroTime = astro.Time.fromDate(time.toUtc());
    final observer = astro.Observer(location.latitude, location.longitude, location.elevation);
    
    astro.Body body;
    switch (object.id) {
      case 'sun':
        body = astro.Body.Sun;
        break;
      case 'moon':
        body = astro.Body.Moon;
        break;
      case 'mercury':
        body = astro.Body.Mercury;
        break;
      case 'venus':
        body = astro.Body.Venus;
        break;
      case 'mars':
        body = astro.Body.Mars;
        break;
      case 'jupiter':
        body = astro.Body.Jupiter;
        break;
      case 'saturn':
        body = astro.Body.Saturn;
        break;
      case 'uranus':
        body = astro.Body.Uranus;
        break;
      case 'neptune':
        body = astro.Body.Neptune;
        break;
      default:
        // Stars/Constellations
        if (object.rightAscension != null && object.declination != null) {
            // Convert RA/Dec to Az/Alt directly using local sidereal time
            // For now return dummy if we don't have the star implemented via library directly
            return _calculateStarPosition(object.rightAscension!, object.declination!, location, time);
        }
        throw UnimplementedError('Body not supported by astronomy engine natively without RA/Dec');
    }

    final equ = astro.equator(body, astroTime, observer, true, true);
    final hor = astro.horizon(astroTime, observer, equ.ra, equ.dec, astro.Refraction.Normal);

    return CelestialPosition(
      azimuth: hor.azimuth,
      altitude: hor.altitude,
      distance: equ.dist,
    );
  }

  @override
  Map<String, dynamic> getMoonPhase(DateTime time) {
    final astroTime = astro.Time.fromDate(time.toUtc());
    final phase = astro.moonPhase(astroTime);
    final illum = astro.illumination(astro.Body.Moon, astroTime);
    
    return {
      'phaseDegrees': phase,
      'fraction': illum.fraction,
    };
  }
  
  CelestialPosition _calculateStarPosition(double raHours, double decDegrees, ObserverLocation location, DateTime time) {
    final astroTime = astro.Time.fromDate(time.toUtc());
    final observer = astro.Observer(location.latitude, location.longitude, location.elevation);
    
    // RA/Dec in astronomy engine is in J2000 or current epoch. Let's assume current.
    final hor = astro.horizon(astroTime, observer, raHours, decDegrees, astro.Refraction.Normal);
    
    return CelestialPosition(
      azimuth: hor.azimuth,
      altitude: hor.altitude,
      distance: null, // Stars are very far
    );
  }
}
