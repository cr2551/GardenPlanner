import 'package:flutter/material.dart';

import '../services/garden_store.dart';
import 'discover_screen.dart';
import 'garden_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  // Lifted so the resolved location survives switching tabs.
  String _location = '';

  void _goToGarden() {
    setState(() => _index = 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DiscoverScreen(
            location: _location,
            onLocationChanged: (v) => setState(() => _location = v),
            onPlantAdded: _goToGarden,
          ),
          const GardenScreen(),
        ],
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: GardenStore.instance,
        builder: (context, _) {
          final count = GardenStore.instance.count;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.travel_explore_outlined),
                selectedIcon: Icon(Icons.travel_explore),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.yard_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.yard),
                ),
                label: 'My Garden',
              ),
            ],
          );
        },
      ),
    );
  }
}
