import 'package:flutter/material.dart';
import 'sky_map_painter.dart';

class SkyMapScreen extends StatefulWidget {
  const SkyMapScreen({super.key});

  @override
  State<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends State<SkyMapScreen> {
  // We'll hook this up to SensorService and AstronomyService later via Provider
  double _currentHeading = 0.0;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sky Map', style: TextStyle(fontWeight: FontWeight.w300)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF1a1a2e), Color(0xFF0f0f1a), Colors.black],
            radius: 1.2,
          ),
        ),
        child: Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth < constraints.maxHeight 
                  ? constraints.maxWidth * 0.9 
                  : constraints.maxHeight * 0.9;
                  
              return Transform.rotate(
                angle: -_currentHeading * (3.14159 / 180.0), // Rotate map based on heading
                child: CustomPaint(
                  size: Size(size, size),
                  painter: SkyMapPainter(
                    celestialPositions: [], // To be populated
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
