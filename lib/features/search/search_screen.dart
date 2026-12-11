import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../application/sky_state_provider.dart';
import '../../domain/celestial_object.dart';
import '../../domain/celestial_position.dart';
import '../find_object/find_object_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SkyStateProvider>(context);
    final allObjects = provider.allTrackedObjects;
    
    final filtered = allObjects.where((e) {
      return e.key.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(
            hintText: 'Search the sky...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white54),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
          },
        ),
        backgroundColor: const Color(0xFF1a1a2e),
      ),
      body: ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final obj = filtered[index].key;
          final pos = filtered[index].value;
          
          return ListTile(
            leading: _getIconForType(obj.type),
            title: Text(obj.name),
            subtitle: Text(pos.isVisible ? '● Visible (Alt: ${pos.altitude.toStringAsFixed(1)}°)' : '○ Below horizon'),
            trailing: IconButton(
              icon: const Icon(Icons.explore),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FindObjectScreen(targetObject: obj, targetPosition: pos)),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _getIconForType(CelestialType type) {
    switch (type) {
      case CelestialType.sun: return const Text('☀️', style: TextStyle(fontSize: 24));
      case CelestialType.moon: return const Text('🌙', style: TextStyle(fontSize: 24));
      case CelestialType.planet: return const Text('🪐', style: TextStyle(fontSize: 24));
      case CelestialType.star: return const Text('⭐', style: TextStyle(fontSize: 24));
      default: return const Icon(Icons.star_border);
    }
  }
}
