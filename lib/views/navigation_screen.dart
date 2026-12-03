import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/destination.dart';
import '../models/floor_map.dart';
import '../models/navigation_node.dart';
import '../painters/route_painter.dart';
import '../repositories/floor_map_repository.dart';
import '../repositories/floor_transition_repository.dart';
import '../repositories/navigation_repository.dart';
import '../services/navigation_service.dart';
import '../theme/app_theme.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_reached_screen.dart';

class _StartOption {
  final Destination destination;

  const _StartOption(this.destination);
}

class NavigationScreen extends StatefulWidget {
  final Destination destination;

  const NavigationScreen({
    super.key,
    required this.destination,
  });

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final FloorMapRepository _floorMapRepository = FloorMapRepository();
  final FloorTransitionRepository _transitionRepository =
      FloorTransitionRepository();
  final NavigationRepository _repository = NavigationRepository();
  final NavigationService _navigationService = NavigationService();
  final TransformationController _mapController = TransformationController();

  String? _startOptionId;
  List<NavigationNode> _route = [];
  List<NavigationNode> _firstLegRoute = [];
  String? _transitionLabel;
  bool _showDebugNodes = false;

  FloorMap? get _destinationFloorMap =>
      _floorMapRepository.getFloorMap(widget.destination.floor);

  bool get _isDestinationSupported =>
      widget.destination.building == 'Quadricentennial Building' &&
      _floorMapRepository.supportsNavigation(widget.destination.floor) &&
      widget.destination.navigationNodeId != null;

  List<_StartOption> get _startOptions {
    final destinations = DestinationViewModel.shared.allDestinations;

    return destinations
        .where(
          (destination) =>
              destination.building == 'Quadricentennial Building' &&
              destination.navigationNodeId != null &&
              _floorMapRepository.supportsNavigation(destination.floor) &&
              destination.id != widget.destination.id,
        )
        .map(_StartOption.new)
        .toList();
  }

  _StartOption? get _selectedStart {
    for (final option in _startOptions) {
      if (option.destination.id == _startOptionId) {
        return option;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    DestinationViewModel.shared.loadDestinations();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _resetMap() {
    _mapController.value = Matrix4.identity();
  }

  void _calculateRoute() {
    final start = _selectedStart?.destination;
    final destination = widget.destination;

    if (start == null ||
        destination.navigationNodeId == null ||
        !_isDestinationSupported) {
      return;
    }

    final startNodes = _repository.getNodes(start.floor);
    final destinationNodes = _repository.getNodes(destination.floor);

    final startMap = _floorMapRepository.getFloorMap(start.floor);
    final destinationMap = _destinationFloorMap;

    if (startMap == null || destinationMap == null) return;

    // Same-floor route.
    if (start.floor == destination.floor) {
      final route = _navigationService.findShortestPath(
        startNodes,
        start.navigationNodeId!,
        destination.navigationNodeId!,
        mapWidth: destinationMap.width,
        mapHeight: destinationMap.height,
      );

      setState(() {
        _firstLegRoute = [];
        _transitionLabel = null;
        _route = route;
      });

      _resetMap();

      if (route.isEmpty) {
        _showMessage('No available route found.');
      }

      return;
    }

    // Cross-floor route through a known elevator connection.
    final transition = _transitionRepository.find(
      start.floor,
      destination.floor,
    );

    if (transition == null) {
      setState(() {
        _firstLegRoute = [];
        _transitionLabel = null;
        _route = [];
      });

      _showMessage(
        'A verified elevator connection between ${start.floor} '
        'and ${destination.floor} has not been added yet.',
      );
      return;
    }

    final firstLeg = _navigationService.findShortestPath(
      startNodes,
      start.navigationNodeId!,
      transition.fromNodeId,
      mapWidth: startMap.width,
      mapHeight: startMap.height,
    );

    final secondLeg = _navigationService.findShortestPath(
      destinationNodes,
      transition.toNodeId,
      destination.navigationNodeId!,
      mapWidth: destinationMap.width,
      mapHeight: destinationMap.height,
    );

    if (firstLeg.isEmpty || secondLeg.isEmpty) {
      setState(() {
        _firstLegRoute = [];
        _transitionLabel = null;
        _route = [];
      });

      _showMessage('The selected cross-floor route is not available.');
      return;
    }

    setState(() {
      _firstLegRoute = firstLeg;
      _transitionLabel = transition.label;
      _route = secondLeg;
    });

    _resetMap();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildRouteMap() {
    if (!_isDestinationSupported || _destinationFloorMap == null) {
      return Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.paleGreen,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Navigation is not yet available for this location.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final nodes = _repository.getNodes(widget.destination.floor);

    return Container(
      height: 350,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.lightGreen),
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
                  aspectRatio: _destinationFloorMap!.aspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SvgPicture.asset(
                        _destinationFloorMap!.assetPath,
                        fit: BoxFit.contain,
                      ),
                      IgnorePointer(
                        child: CustomPaint(
                          painter: RoutePainter(
                            route: _route,
                            debugNodes: nodes,
                            showDebugNodes: _showDebugNodes,
                          ),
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
                  color: AppColors.primaryGreen,
                ),
                onPressed: _resetMap,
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.lightGreen,
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.primaryGreen),
                    const SizedBox(width: 10),
                    Expanded(child: Text(instruction)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _nodeName(String id, String floor) {
    for (final destination
        in DestinationViewModel.shared.allDestinations) {
      if (destination.floor == floor &&
          destination.navigationNodeId == id) {
        return destination.name;
      }
    }

    for (final node in _repository.getNodes(floor)) {
      if (node.id == id) return node.name ?? node.id;
    }

    return id;
  }

  List<Widget> _buildInstructions() {
    final start = _selectedStart?.destination;
    final destination = widget.destination;

    if (start == null || _route.isEmpty) return [];

    final steps = <Widget>[];
    var stepNumber = 1;

    if (_firstLegRoute.isNotEmpty) {
      steps.add(
        _buildDirectionStep(
          number: '${stepNumber++}',
          instruction:
              'Start at ${start.name} and follow the route to '
              '${_nodeName(_firstLegRoute.last.id, start.floor)}.',
          icon: Icons.my_location_rounded,
        ),
      );

      steps.add(
        _buildDirectionStep(
          number: '${stepNumber++}',
          instruction: _transitionLabel!,
          icon: Icons.elevator_outlined,
        ),
      );
    }

    for (var index = 0; index < _route.length; index++) {
      final node = _route[index];

      final String instruction;
      if (index == _route.length - 1) {
        instruction = 'Proceed to ${destination.name}.';
      } else if (index == 0 && _firstLegRoute.isNotEmpty) {
        instruction =
            'Continue from the elevator toward ${_nodeName(node.id, destination.floor)}.';
      } else if (index == 0) {
        instruction = 'Start at ${_nodeName(node.id, destination.floor)}.';
      } else {
        instruction =
            'Continue toward ${_nodeName(node.id, destination.floor)}.';
      }

      steps.add(
        _buildDirectionStep(
          number: '${stepNumber++}',
          instruction: instruction,
          icon: index == _route.length - 1
              ? Icons.flag_outlined
              : Icons.directions_walk_rounded,
        ),
      );
    }

    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final options = _startOptions;

    return Scaffold(
      appBar: AppBar(title: const Text('Navigation')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Indoor navigation prototype',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Your Destination',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                destination.name,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.apartment_outlined,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(destination.building)),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.layers_outlined,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Text(destination.floor),
                ],
              ),
              const SizedBox(height: 22),
              if (_isDestinationSupported) ...[
                const Text(
                  'Starting Location',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _startOptionId,
                  decoration: const InputDecoration(
                    labelText: 'Choose where you are',
                    prefixIcon: Icon(Icons.my_location_rounded),
                  ),
                  hint: const Text('Select a campus location'),
                  items: options.map((option) {
                    final item = option.destination;
                    return DropdownMenuItem<String>(
                      value: item.id,
                      child: Text(
                        '${item.name} • ${item.floor}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _startOptionId = value;
                      _route = [];
                      _firstLegRoute = [];
                      _transitionLabel = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        _selectedStart == null ? null : _calculateRoute,
                    icon: const Icon(Icons.route_rounded),
                    label: const Text('Find Route'),
                  ),
                ),
                const SizedBox(height: 22),
              ],
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Route Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (_isDestinationSupported)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Debug nodes',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Switch(
                          value: _showDebugNodes,
                          onChanged: (value) {
                            setState(() {
                              _showDebugNodes = value;
                            });
                          },
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _buildRouteMap(),
              if (_route.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    _LegendItem(
                      color: Colors.blue,
                      label: 'Start',
                    ),
                    _LegendItem(
                      color: AppColors.primaryGreen,
                      label: 'Route',
                    ),
                    _LegendItem(
                      color: Colors.red,
                      label: 'Destination',
                    ),
                    _LegendItem(
                      color: Colors.orange,
                      label: 'Debug node',
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Route Waypoints',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ..._buildInstructions(),
              ],
              const SizedBox(height: 12),
              const Text(
                'Routes use predefined map waypoints. The starting '
                'location is selected manually, and cross-floor '
                'connections are only enabled where an elevator '
                'connection has been added to the map data.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _route.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DestinationReachedScreen(
                                destination: destination,
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Arrived'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
