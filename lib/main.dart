import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'application/sky_state_provider.dart';
import 'services/astronomy_service.dart';
import 'services/location_service.dart';
import 'services/sensor_service.dart';
import 'features/home/home_screen.dart';

void main() {
  runApp(const VyomApp());
}

class VyomApp extends StatelessWidget {
  const VyomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AstronomyService>(create: (_) => AstronomyService()),
        Provider<LocationService>(create: (_) => LocationService()),
        Provider<SensorService>(create: (_) => SensorService()),
        ChangeNotifierProxyProvider<AstronomyService, SkyStateProvider>(
          create: (context) => SkyStateProvider(Provider.of<AstronomyService>(context, listen: false)),
          update: (context, astroService, previous) => previous ?? SkyStateProvider(astroService),
        ),
      ],
      child: MaterialApp(
        title: 'VYOM',
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF000000), // Deep space dark
          colorScheme: const ColorScheme.dark(
            primary: Colors.blueGrey,
            secondary: Colors.amber,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
