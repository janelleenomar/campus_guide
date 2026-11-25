
import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final DestinationViewModel _viewModel = DestinationViewModel.shared;
  final TransformationController _mapController = TransformationController();

  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Classrooms',
    'Offices',
    'Facilities',
  ];

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final scale = _mapController.value.getMaxScaleOnAxis();
    final newScale = (scale * factor).clamp(0.5, 4.0).toDouble();

    _mapController.value = Matrix4.identity()..scale(newScale);
  }

  void _resetZoom() {
    _mapController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final allDestinations = _viewModel.allDestinations;

    final destinations = _selectedFilter == 'All'
        ? allDestinations
        : allDestinations.where((destination) {
            return destination.category == _selectedFilter;
          }).toList();

    return Scaffold(
      appBar: null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Explore Campus',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Interactive map preview
            Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: InteractiveViewer(
                      transformationController: _mapController,
                      minScale: 0.5,
                      maxScale: 4.0,
                      boundaryMargin: const EdgeInsets.all(100),
                      child: Stack(
                        children: [
                          const Center(
                            child: Icon(
                              Icons.map_outlined,
                              size: 120,
                              color: Colors.green,
                            ),
                          ),
                          ...destinations.asMap().entries.map((entry) {
                            final index = entry.key;
                            final destination = entry.value;

                            return Positioned(
                              top: 25.0 + (index * 65.0),
                              left: 25.0 + (index * 55.0),
                              child: _mapMarker(context, destination),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),

                  // Zoom controls
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Column(
                      children: [
                        _zoomButton(
                          Icons.add,
                          'Zoom in',
                          () => _zoom(1.25),
                        ),
                        const SizedBox(height: 6),
                        _zoomButton(
                          Icons.remove,
                          'Zoom out',
                          () => _zoom(0.8),
                        ),
                        const SizedBox(height: 6),
                        _zoomButton(
                          Icons.refresh,
                          'Reset zoom',
                          _resetZoom,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Filter Locations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (_) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Available Destinations',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: destinations.length,
                itemBuilder: (context, index) {
                  final destination = destinations[index];

                  return ListTile(
                    leading: const Icon(Icons.location_on),
                    title: Text(destination.name),
                    subtitle: Text(destination.building),
                    onTap: () {
                      _openDestination(context, destination);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _zoomButton(
    IconData icon,
    String tooltip,
    VoidCallback onPressed,
  ) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: IconButton(
        icon: Icon(icon, color: Colors.green),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  Widget _mapMarker(BuildContext context, Destination destination) {
    return IconButton(
      icon: const Icon(
        Icons.location_pin,
        color: Colors.red,
        size: 36,
      ),
      tooltip: destination.name,
      onPressed: () {
        _openDestination(context, destination);
      },
    );
  }

  void _openDestination(BuildContext context, Destination destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DestinationDetailsScreen(destination: destination),
      ),
    );
  }
}
