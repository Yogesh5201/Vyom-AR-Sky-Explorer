import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import '../../application/sky_state_provider.dart';
import '../../core/utilities/ar_projection.dart';
import '../../domain/device_orientation.dart';
import '../../domain/celestial_object.dart';
import '../../domain/celestial_position.dart';

class ARSkyScreen extends StatefulWidget {
  const ARSkyScreen({super.key});

  @override
  State<ARSkyScreen> createState() => _ARSkyScreenState();
}

class _ARSkyScreenState extends State<ARSkyScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;

  // Mock orientation for demonstration, would come from SensorService stream
  final DeviceOrientation _currentOrientation = const DeviceOrientation(heading: 108.0, pitch: 35.0, roll: 0.0);

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first, 
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Camera Layer
          if (_isCameraInitialized)
            SizedBox.expand(
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(child: CircularProgressIndicator()),

          // 2. AR Overlay Layer
          Consumer<SkyStateProvider>(
            builder: (context, provider, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: AROverlayPainter(
                  visibleObjects: provider.visibleObjects,
                  orientation: _currentOrientation,
                  fovX: 60.0, // Approximate horizontal FOV of phone camera
                  fovY: 80.0, // Approximate vertical FOV of phone camera
                ),
              );
            },
          ),

          // 3. UI Controls
          Positioned(
            bottom: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.map, color: Colors.white, size: 32),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          
          Positioned(
            top: 50,
            left: 20,
            child: const Text('DEBUG AR', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class AROverlayPainter extends CustomPainter {
  final List<MapEntry<CelestialObject, CelestialPosition>> visibleObjects;
  final DeviceOrientation orientation;
  final double fovX;
  final double fovY;

  AROverlayPainter({
    required this.visibleObjects,
    required this.orientation,
    required this.fovX,
    required this.fovY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var entry in visibleObjects) {
      final obj = entry.key;
      final pos = entry.value;

      final screenPos = ARProjection.calculateScreenPosition(
        objectAzimuth: pos.azimuth,
        objectAltitude: pos.altitude,
        deviceOrientation: orientation,
        screenSize: size,
        fovXDegrees: fovX,
        fovYDegrees: fovY,
      );

      if (screenPos != null) {
        _drawCelestialBody(canvas, obj, pos, screenPos);
      }
    }
    
    // Draw crosshair at center
    _drawCrosshair(canvas, size);
  }

  void _drawCrosshair(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.0;
      
    canvas.drawLine(Offset(center.dx - 10, center.dy), Offset(center.dx + 10, center.dy), paint);
    canvas.drawLine(Offset(center.dx, center.dy - 10), Offset(center.dx, center.dy + 10), paint);
  }

  void _drawCelestialBody(Canvas canvas, CelestialObject obj, CelestialPosition pos, Offset screenPos) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    String marker = '';
    
    if (obj.type == CelestialType.sun) {
      paint.color = Colors.amber;
      canvas.drawCircle(screenPos, 20.0, paint);
      marker = '☀️';
    } else if (obj.type == CelestialType.moon) {
      paint.color = Colors.white;
      canvas.drawCircle(screenPos, 15.0, paint);
      marker = '🌙';
    } else if (obj.type == CelestialType.planet) {
      paint.color = Colors.deepOrangeAccent;
      canvas.drawCircle(screenPos, 8.0, paint);
      marker = '🪐';
    } else {
      paint.color = Colors.white70;
      canvas.drawCircle(screenPos, 3.0, paint);
      marker = '⭐';
    }

    _drawText(canvas, marker, Offset(screenPos.dx - 10, screenPos.dy - 35), Colors.white, 20);
    _drawText(canvas, '${obj.name}\nAlt: ${pos.altitude.toInt()}°', Offset(screenPos.dx + 15, screenPos.dy), Colors.white70, 12);
  }

  void _drawText(Canvas canvas, String text, Offset position, Color color, double fontSize) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: fontSize)),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant AROverlayPainter oldDelegate) => true;
}
