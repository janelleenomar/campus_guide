import '../repositories/floor_map_repository.dart';
import '../theme/app_theme.dart';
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
  final FloorMapRepository _floorMapRepository = FloorMapRepository();

  final TransformationController _mapController = TransformationController();

  // Enable only when collecting map coordinates.
  static const bool _enableCoordinatePicker = false;

  String _selectedFilter = 'All';
  String _selectedFloor = 'Ground Floor';

  String get _selectedMapAsset =>
      _floorMapRepository.getMapAsset(_selectedFloor)!;

  final List<String> _filters = [
    'All',
    'Classrooms',
    'Laboratories',
    'Offices',
    'Facilities',
  ];

  // Show only categories that actually exist on the selected floor.
  // This prevents users from selecting a category that has no locations
  // on the current floor.
  List<String> get _availableFilters {
    final floorDestinations = _viewModel.allDestinations.where(
      (destination) => destination.floor == _selectedFloor,
    );

    return _filters.where((filter) {
      return filter == 'All' ||
          floorDestinations.any(
            (destination) => destination.category == filter,
          );
    }).toList();
  }

  final List<String> _floors = FloorMapRepository.allFloors;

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

    _mapController.value = Matrix4.diagonal3Values(
      newScale,
      newScale,
      newScale,
    );
  }

  void _resetZoom() {
    _mapController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final allDestinations = _viewModel.allDestinations;

    final destinations = allDestinations.where((destination) {
      final matchesFilter =
          _selectedFilter == 'All' || destination.category == _selectedFilter;

      final matchesFloor = destination.floor == _selectedFloor;

      return matchesFilter && matchesFloor;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Select Floor',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        // Floor Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _floors.map((floor) {
              final isSelected = _selectedFloor == floor;

              final isAvailable = _floorMapRepository.isMapAvailable(floor);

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
                  selectedColor: AppColors.primaryGreen,
                  backgroundColor: Colors.grey.shade100,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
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

                      // Start with all destinations whenever the floor changes.
                      // A category selected on another floor may hide valid
                      // locations on this floor.
                      _selectedFilter = 'All';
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
                    child: _buildInteractiveMap(destinations),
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
                      _zoomButton(Icons.add, 'Zoom In', () => _zoom(1.25)),
                      const SizedBox(height: 6),
                      _zoomButton(Icons.remove, 'Zoom Out', () => _zoom(0.8)),
                      const SizedBox(height: 6),
                      _zoomButton(Icons.refresh, 'Reset Zoom', _resetZoom),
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
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        // Category Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _availableFilters.map((filter) {
              final isSelected = _selectedFilter == filter;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: AppColors.primaryGreen,
                  backgroundColor: Colors.grey.shade100,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${destinations.length} found',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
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
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  'No locations available on $_selectedFloor.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          )
        else
          ...destinations.map(
            (destination) => _buildLocationCard(context, destination),
          ),
      ],
    );
  }

  // Interactive Map with Destination Markers
  Widget _buildInteractiveMap(List<Destination> destinations) {
    final floorMap = _floorMapRepository.getFloorMap(_selectedFloor);

    // Display the SVG without markers if no configuration exists.
    if (floorMap == null) {
      return SvgPicture.asset(_selectedMapAsset, fit: BoxFit.contain);
    }

    return Center(
      child: AspectRatio(
        aspectRatio: floorMap.aspectRatio,
        child: LayoutBuilder(
          builder: (context, mapConstraints) {
            final width = mapConstraints.maxWidth;
            final height = mapConstraints.maxHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,

                  // Developer coordinate picker
                  onTapUp: _enableCoordinatePicker
                      ? (details) {
                          final x = details.localPosition.dx / width;

                          final y = details.localPosition.dy / height;

                          debugPrint(
                            'mapX: ${x.toStringAsFixed(4)}, '
                            'mapY: ${y.toStringAsFixed(4)},',
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'X: ${x.toStringAsFixed(4)} | '
                                'Y: ${y.toStringAsFixed(4)}',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      : null,

                  child: SvgPicture.asset(
                    _selectedMapAsset,
                    fit: BoxFit.contain,
                  ),
                ),

                // Destination Markers
                // Destination Markers
                ...destinations
                    .where(
                      (d) =>
                          !_enableCoordinatePicker &&
                          d.mapX != null &&
                          d.mapY != null,
                    )
                    .map((destination) {
                      return Positioned(
                        left: width * destination.mapX! - 18,
                        top: height * destination.mapY! - 36,
                        child: GestureDetector(
                          onTap: () {
                            _openDestination(context, destination);
                          },
                          child: Tooltip(
                            message: destination.name,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 36,
                            ),
                          ),
                        ),
                      );
                    }),
              ],
            );
          },
        ),
      ),
    );
  }

  // Zoom Control Button
  Widget _zoomButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: IconButton(
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        padding: const EdgeInsets.all(6),
        iconSize: 20,
        icon: Icon(icon, color: AppColors.primaryGreen),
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
        builder: (context) => FullScreenMap(
          floorName: _selectedFloor,
          mapAsset: _selectedMapAsset,
        ),
      ),
    );
  }

  // Location card styled consistently with Browse Locations and Saved Locations.
  Widget _buildLocationCard(BuildContext context, Destination destination) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080B3D2E),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDestination(context, destination),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.paleGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(destination.category),
                  color: AppColors.primaryGreen,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${destination.building} · ${destination.floor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        destination.category,
                        style: const TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Category Icons
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Classrooms':
        return Icons.school_outlined;
      case 'Laboratories':
        return Icons.computer_outlined;
      case 'Offices':
        return Icons.business_outlined;
      case 'Facilities':
        return Icons.apartment_outlined;
      default:
        return Icons.location_on_outlined;
    }
  }

  // Open Destination Details
  void _openDestination(BuildContext context, Destination destination) {
    _viewModel.selectDestination(destination);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DestinationDetailsScreen(destination: destination),
      ),
    );
  }
}

// Full-Screen Map Page
class FullScreenMap extends StatefulWidget {
  final String floorName;
  final String mapAsset;

  const FullScreenMap({
    super.key,
    required this.floorName,
    required this.mapAsset,
  });

  @override
  State<FullScreenMap> createState() => _FullScreenMapState();
}

class _FullScreenMapState extends State<FullScreenMap> {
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
      backgroundColor: AppColors.warmWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          '${widget.floorName} Map',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Map',
            icon: const Icon(
              Icons.center_focus_strong,
              color: AppColors.primaryGreen,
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
                  widget.mapAsset,
                  fit: BoxFit.contain,
                  placeholderBuilder: (context) => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        tooltip: 'Reset Map',
        onPressed: _resetMap,
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }
}
