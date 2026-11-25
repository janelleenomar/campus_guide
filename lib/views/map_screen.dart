import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

  final TransformationController _mapController =
      TransformationController();

  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF166534);
  static const Color lightGreen = Color(0xFFDCFCE7);

  String _selectedFilter = 'All';
  String _selectedFloor = 'Ground Floor';

  final List<String> _filters = [
    'All',
    'Classrooms',
    'Offices',
    'Facilities',
  ];

  final List<String> _floors = [
    'Ground Floor',
    '7th Floor',
    '10th Floor',
    '16th Floor',
  ];

  @override
  void initState() {
    super.initState();
    _viewModel.loadDestinations();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final scale = _mapController.value.getMaxScaleOnAxis();
    final newScale = (scale * factor).clamp(1.0, 5.0).toDouble();

    _mapController.value = Matrix4.identity()..scale(newScale);
  }

  void _resetZoom() {
    _mapController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final allDestinations = _viewModel.allDestinations;

    final destinations = allDestinations.where((destination) {
      final matchesFilter =
          _selectedFilter == 'All' ||
          destination.category == _selectedFilter;

      final matchesFloor = destination.floor == _selectedFloor;

      return matchesFilter && matchesFloor;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Select Floor',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        // Floor Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _floors.map((floor) {
              final isSelected = _selectedFloor == floor;
              final isAvailable = floor == 'Ground Floor';

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(floor),
                      if (!isAvailable) ...[
                        const SizedBox(width: 5),
                        Icon(
                          Icons.lock_outline,
                          size: 14,
                          color: isSelected
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
                      ],
                    ],
                  ),
                  selected: isSelected,
                  selectedColor: primaryGreen,
                  backgroundColor: Colors.grey.shade100,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) {
                    if (!isAvailable) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$floor map is coming soon!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _selectedFloor = floor;
                    });

                    _resetZoom();
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 18),

        // Interactive Floor Map
        Container(
          width: double.infinity,
          height: 240,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    transformationController: _mapController,
                    minScale: 1.0,
                    maxScale: 5.0,
                    panEnabled: true,
                    scaleEnabled: true,
                    boundaryMargin: const EdgeInsets.all(80),
                    child: SvgPicture.asset(
                      'assets/maps/ground_floor.svg',
                      fit: BoxFit.contain,
                      placeholderBuilder: (context) => const Center(
                        child: CircularProgressIndicator(
                          color: primaryGreen,
                        ),
                      ),
                    ),
                  ),
                ),

                // Map Controls
                Positioned(
                  top: 8,
                  right: 8,
                  child: Column(
                    children: [
                      _zoomButton(
                        Icons.fullscreen,
                        'View Full Screen',
                        () => _openFullScreenMap(context),
                      ),
                      const SizedBox(height: 6),
                      _zoomButton(
                        Icons.add,
                        'Zoom In',
                        () => _zoom(1.25),
                      ),
                      const SizedBox(height: 6),
                      _zoomButton(
                        Icons.remove,
                        'Zoom Out',
                        () => _zoom(0.8),
                      ),
                      const SizedBox(height: 6),
                      _zoomButton(
                        Icons.refresh,
                        'Reset Zoom',
                        _resetZoom,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Explore by Category',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        // Category Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((filter) {
              final isSelected = _selectedFilter == filter;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: primaryGreen,
                  backgroundColor: Colors.grey.shade100,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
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

        const SizedBox(height: 18),

        // Available Locations Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Available Locations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${destinations.length} found',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Destination List
        if (destinations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 35),
            child: Column(
              children: [
                Icon(
                  Icons.location_off_outlined,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No locations found',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No locations available on $_selectedFloor.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          )
        else
          ...destinations.map(
            (destination) => _buildLocationCard(
              context,
              destination,
            ),
          ),
      ],
    );
  }

  // Zoom Control Button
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
        constraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        padding: const EdgeInsets.all(6),
        iconSize: 20,
        icon: Icon(icon, color: primaryGreen),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  // Open Full-Screen Map
  void _openFullScreenMap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FullScreenMap(),
      ),
    );
  }

  // Location Card
  Widget _buildLocationCard(
    BuildContext context,
    Destination destination,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: lightGreen,
          child: Icon(
            _getCategoryIcon(destination.category),
            color: darkGreen,
          ),
        ),
        title: Text(
          destination.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${destination.building} • ${destination.floor}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          _openDestination(context, destination);
        },
      ),
    );
  }

  // Category Icons
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Classrooms':
        return Icons.school_outlined;
      case 'Offices':
        return Icons.business_outlined;
      case 'Facilities':
        return Icons.apartment_outlined;
      default:
        return Icons.location_on_outlined;
    }
  }

  // Open Destination Details
  void _openDestination(
    BuildContext context,
    Destination destination,
  ) {
    _viewModel.selectDestination(destination);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DestinationDetailsScreen(
          destination: destination,
        ),
      ),
    );
  }
}

// Full-Screen Map Page
class FullScreenMap extends StatefulWidget {
  const FullScreenMap({super.key});

  @override
  State<FullScreenMap> createState() => _FullScreenMapState();
}

class _FullScreenMapState extends State<FullScreenMap> {
  static const Color primaryGreen = Color(0xFF16A34A);

  final TransformationController _transformationController =
      TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetMap() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Ground Floor Map',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Map',
            icon: const Icon(
              Icons.center_focus_strong,
              color: primaryGreen,
            ),
            onPressed: _resetMap,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return InteractiveViewer(
              transformationController: _transformationController,
              minScale: 0.5,
              maxScale: 8.0,
              panEnabled: true,
              scaleEnabled: true,
              boundaryMargin: const EdgeInsets.all(200),
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: SvgPicture.asset(
                  'assets/maps/ground_floor.svg',
                  fit: BoxFit.contain,
                  placeholderBuilder: (context) => const Center(
                    child: CircularProgressIndicator(
                      color: primaryGreen,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        tooltip: 'Reset Map',
        onPressed: _resetMap,
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }
}