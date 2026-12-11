import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../application/sky_state_provider.dart';
import '../../domain/celestial_object.dart';
import '../ar_sky/ar_sky_screen.dart';
import '../sky_map/sky_map_screen.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skyProvider = Provider.of<SkyStateProvider>(context);
    final sunEntries = skyProvider.allTrackedObjects.where((e) => e.key.type == CelestialType.sun);
    final sunPos = sunEntries.isNotEmpty ? sunEntries.first.value : null;

    final moonEntries = skyProvider.allTrackedObjects.where((e) => e.key.type == CelestialType.moon);
    final moonPos = moonEntries.isNotEmpty ? moonEntries.first.value : null;

    return Scaffold(
      backgroundColor: const Color(0xFF07070F), // Deep space dark
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('VYOM', style: TextStyle(fontSize: 24, letterSpacing: 4.0, fontWeight: FontWeight.w300, color: Colors.white70)),
              const SizedBox(height: 8),
              const Text('Good evening', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
              const Text('Chandigarh, India', style: TextStyle(fontSize: 16, color: Colors.white54)),
              
              const Spacer(),
              
              Center(
                child: Column(
                  children: [
                    const Text('🌌', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 16),
                    const Text('EXPLORE THE SKY', style: TextStyle(letterSpacing: 2.0, color: Colors.white70)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent.withOpacity(0.2),
                        foregroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        side: const BorderSide(color: Colors.blueAccent),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ARSkyScreen()));
                      },
                      child: const Text('OPEN AR', style: TextStyle(fontSize: 16, letterSpacing: 2.0, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _QuickStatusItem('☀️ Sun', sunPos != null ? '${sunPos.altitude.toInt()}° alt' : '--'),
                  _QuickStatusItem('🌙 Moon', moonPos != null ? '${moonPos.altitude.toInt()}° alt' : '--'),
                  _QuickStatusItem('🪐 Jupiter', 'Visible'),
                ],
              ),
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(icon: const Icon(Icons.map, color: Colors.white), onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SkyMapScreen()));
                  }),
                  IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
                  }),
                  IconButton(icon: const Icon(Icons.settings, color: Colors.white54), onPressed: () {}),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStatusItem extends StatelessWidget {
  final String title;
  final String subtitle;

  const _QuickStatusItem(this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }
}
