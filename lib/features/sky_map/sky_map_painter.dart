import 'package:flutter/material.dart';
import '../../core/utilities/coordinate_conversions.dart';
import '../../domain/celestial_position.dart';
import '../../domain/celestial_object.dart';

class SkyMapPainter extends CustomPainter {
  final List<MapEntry<CelestialObject, CelestialPosition>> celestialPositions;

  SkyMapPainter({required this.celestialPositions});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw background circle (Sky)
    final bgPaint = Paint()
      ..color = const Color(0xFF0a0a15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Draw compass ring
    final ringPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius, ringPaint);

    // Draw Cardinal Directions
    _drawText(canvas, 'N', Offset(center.dx, center.dy - radius - 15), Colors.redAccent);
    _drawText(canvas, 'S', Offset(center.dx, center.dy + radius + 5), Colors.white70);
    _drawText(canvas, 'E', Offset(center.dx + radius + 10, center.dy - 10), Colors.white70);
    _drawText(canvas, 'W', Offset(center.dx - radius - 20, center.dy - 10), Colors.white70);

    // Draw celestial bodies
    for (var entry in celestialPositions) {
      final obj = entry.key;
      final pos = entry.value;

      if (!pos.isVisible) continue;

      final screenPos = CoordinateConversions.azAltToScreen(pos.azimuth, pos.altitude, radius, center);
      
      _drawCelestialBody(canvas, obj, screenPos);
    }
  }

  void _drawCelestialBody(Canvas canvas, CelestialObject obj, Offset pos) {
    Paint paint = Paint()..style = PaintingStyle.fill;
    
    if (obj.type == CelestialType.sun) {
      paint.color = Colors.amber;
      canvas.drawCircle(pos, 8.0, paint);
    } else if (obj.type == CelestialType.moon) {
      paint.color = Colors.white;
      canvas.drawCircle(pos, 6.0, paint);
    } else if (obj.type == CelestialType.planet) {
      paint.color = Colors.deepOrangeAccent;
      canvas.drawCircle(pos, 4.0, paint);
    } else {
      paint.color = Colors.white54;
      canvas.drawCircle(pos, 1.5, paint);
    }

    _drawText(canvas, obj.name, Offset(pos.dx + 8, pos.dy - 8), Colors.white70, 10);
  }

  void _drawText(Canvas canvas, String text, Offset position, Color color, [double fontSize = 14]) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant SkyMapPainter oldDelegate) => true;
}
