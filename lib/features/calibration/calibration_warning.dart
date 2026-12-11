import 'package:flutter/material.dart';
import '../../domain/device_orientation.dart';

class CalibrationWarning extends StatelessWidget {
  final CalibrationState state;

  const CalibrationWarning({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state == CalibrationState.highAccuracy) {
      return const SizedBox.shrink();
    }

    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 48),
          const SizedBox(height: 16),
          const Text(
            'COMPASS NEEDS CALIBRATION',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Move your phone in a figure 8.\n∞',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 16),
          if (state == CalibrationState.magneticInterference)
            const Text(
              'Magnetic interference detected. Move away from metal objects.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.redAccent, fontSize: 14),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey,
            ),
            onPressed: () {
              // Dismiss logic or let it auto-hide via stream
            },
            child: const Text('Continue', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
