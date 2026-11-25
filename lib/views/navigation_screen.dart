import '../viewmodels/destination_viewmodel.dart';
import '../models/floor_map.dart';
import '../repositories/floor_map_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/destination.dart';
import '../models/navigation_node.dart';
import '../repositories/navigation_repository.dart';
import '../services/navigation_service.dart';
import '../painters/route_painter.dart';
import 'destination_reached_screen.dart';

class NavigationScreen extends StatefulWidget {
  final Destination destination;

  const NavigationScreen({super.key, required this.destination});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final FloorMapRepository _floorMapRepository = FloorMapRepository();
  final NavigationRepository _repository = NavigationRepository();

  final NavigationService _navigationService = NavigationService();

  final TransformationController _mapController = TransformationController();

  Map<String, String> get _startingLocations {
    final destinations = DestinationViewModel.shared.allDestinations;

    final nodes = _repository.getNodes(widget.destination.floor);

    final validNodeIds = nodes.map((node) => node.id).toSet();

    return {
      for (final destination in destinations)
        if (destination.floor == widget.destination.floor &&
            destination.building == widget.destination.building &&
            destination.navigationNodeId != null &&
            validNodeIds.contains(destination.navigationNodeId))
          destination.navigationNodeId!: destination.name,
    };
  }

  String? _startNode;
  String? _endNode;

  List<NavigationNode> _route = [];

  FloorMap? get _floorMap =>
      _floorMapRepository.getFloorMap(widget.destination.floor);

  bool get _isSupported =>
      widget.destination.building == 'Quadricentennial Building' &&
      _floorMapRepository.supportsNavigation(widget.destination.floor) &&
      _endNode != null;

  @override
  void initState() {
    super.initState();

    _endNode = widget.destination.navigationNodeId;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _calculateRoute() {
    if (!_isSupported || _startNode == null) return;

    final nodes = _repository.getNodes(widget.destination.floor);

    final route = _navigationService.findShortestPath(
      nodes,
      _startNode!,
      _endNode!,
      mapWidth: _floorMap!.width,
      mapHeight: _floorMap!.height,
    );

    setState(() {
      _route = route;
    });

    _mapController.value = Matrix4.identity();

    if (route.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No available route found.')),
      );
    }
  }

  Widget _buildRouteMap() {
    if (!_isSupported) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Center(
          child: Text(
            'Navigation is not yet available for this location.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Container(
      height: 350,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.green.shade100),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              transformationController: _mapController,
              minScale: 1,
              maxScale: 8,
              boundaryMargin: const EdgeInsets.all(100),
              child: Center(
                child: AspectRatio(
                  aspectRatio: _floorMap!.aspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SvgPicture.asset(
                        _floorMap!.assetPath,
                        fit: BoxFit.contain,
                      ),

                      if (_route.isNotEmpty)
                        IgnorePointer(
                          child: CustomPaint(
                            painter: RoutePainter(route: _route),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            right: 8,
            top: 8,
            child: Material(
              color: Colors.white,
              elevation: 2,
              borderRadius: BorderRadius.circular(8),
              child: IconButton(
                tooltip: 'Reset Map',
                icon: const Icon(
                  Icons.center_focus_strong,
                  color: Colors.green,
                ),
                onPressed: () {
                  _mapController.value = Matrix4.identity();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionStep({
    required String number,
    required String instruction,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.green.shade50,
            child: Text(
              number,
              style: TextStyle(
                color: Colors.green.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.green.shade700),

                  const SizedBox(width: 10),

                  Expanded(child: Text(instruction)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _nodeName(String id) {
    final destinationName = _startingLocations[id];

    if (destinationName != null) {
      return destinationName;
    }

    final nodes = _repository.getNodes(widget.destination.floor);

    for (final node in nodes) {
      if (node.id == id) {
        return node.name ?? node.id;
      }
    }

    return id;
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;

    return Scaffold(
      appBar: AppBar(title: const Text('Navigation')),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Prototype Indoor Navigation',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Your Destination',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),

              const SizedBox(height: 6),

              Text(
                destination.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Icon(Icons.apartment_outlined, color: Colors.green.shade700),
                  const SizedBox(width: 8),
                  Expanded(child: Text(destination.building)),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.layers_outlined, color: Colors.green.shade700),
                  const SizedBox(width: 8),
                  Text(destination.floor),
                ],
              ),

              const SizedBox(height: 22),

              if (_isSupported) ...[
                const Text(
                  'Select Starting Location',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _startNode,
                  decoration: const InputDecoration(
                    labelText: 'Starting Location',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.my_location),
                  ),
                  hint: const Text('Choose your location'),
                  items: _startingLocations.entries
                      .where((entry) => entry.key != _endNode)
                      .map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      })
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _startNode = value;
                      _route = [];
                    });
                  },
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _startNode == null ? null : _calculateRoute,
                    icon: const Icon(Icons.route),
                    label: const Text('Find Route'),
                  ),
                ),

                const SizedBox(height: 22),
              ],

              const Text(
                'Route Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              _buildRouteMap(),

              const SizedBox(height: 12),

              if (_route.isNotEmpty) ...[
                const Row(
                  children: [
                    Icon(Icons.circle, color: Colors.blue, size: 12),
                    SizedBox(width: 6),
                    Text('Start'),
                    SizedBox(width: 16),
                    Icon(Icons.circle, color: Colors.green, size: 12),
                    SizedBox(width: 6),
                    Text('Route'),
                    SizedBox(width: 16),
                    Icon(Icons.circle, color: Colors.red, size: 12),
                    SizedBox(width: 6),
                    Text('Destination'),
                  ],
                ),

                const SizedBox(height: 22),

                const Text(
                  'Route Waypoints',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                ...List.generate(_route.length, (index) {
                  final node = _route[index];

                  String instruction;
                  IconData icon;

                  if (index == 0) {
                    instruction = 'Start at ${_nodeName(node.id)}.';
                    icon = Icons.my_location;
                  } else if (index == _route.length - 1) {
                    instruction = 'Proceed to ${destination.name}.';
                    icon = Icons.flag_outlined;
                  } else {
                    instruction = 'Continue toward ${_nodeName(node.id)}.';
                    icon = Icons.directions_walk;
                  }

                  return _buildDirectionStep(
                    number: '${index + 1}',
                    instruction: instruction,
                    icon: icon,
                  );
                }),
              ],

              const SizedBox(height: 12),

              Text(
                'Prototype only. Routes are calculated from '
                'predefined waypoints and have not yet been '
                'verified for actual pedestrian navigation. '
                'The starting location is manually selected.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _route.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DestinationReachedScreen(
                                destination: destination,
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Arrived'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
