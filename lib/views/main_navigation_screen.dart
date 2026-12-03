import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'home_screen.dart';
import 'locations_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MapScreen(),
    SavedScreen(),
    LocationsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    DestinationViewModel.shared.loadDestinations();
    DestinationViewModel.shared.loadSavedDestinations();
  }

  String get _title {
    switch (_selectedIndex) {
      case 1:
        return 'Campus Map';
      case 2:
        return 'Saved Locations';
      case 3:
        return 'Campus Locations';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = _selectedIndex != 0;

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(_title),
              actions: [
                IconButton(
                  tooltip: 'Profile',
                  icon: const Icon(Icons.account_circle_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                  },
                ),
              ],
            )
          : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          DestinationViewModel.shared.clearSearch();

          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Locations',
          ),
        ],
      ),
    );
  }
}
