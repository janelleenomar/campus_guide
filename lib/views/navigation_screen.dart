import 'dart:math' as math;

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

  const NavigationScreen({super.key, required this.destination});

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
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _routeMapKey = GlobalKey();

  late Destination _destination;
  String? _startOptionId;
  List<NavigationNode> _route = [];
  List<NavigationNode> _firstLegRoute = [];
  String? _transitionLabel;
  bool _showDebugNodes = false;
  bool _showDebugLabels = false;
  bool _showStartingFloor = false;
  bool _suppressMessages = false;
  bool _routeCalculated = false;
  bool _navigationStarted = false;

  bool get _hasCrossFloorRoute =>
      _firstLegRoute.isNotEmpty && _route.isNotEmpty;

  bool get _viewingStartingFloor => _hasCrossFloorRoute && _showStartingFloor;

  String get _visibleFloor => _viewingStartingFloor
      ? _selectedStart!.destination.floor
      : _destination.floor;

  void _selectRouteFloor(bool startingFloor) {
    setState(() => _showStartingFloor = startingFloor);
    _resetMap();
  }

  Widget _buildFloorSelector() {
    final startFloor = _selectedStart!.destination.floor;
    final destinationFloor = _destination.floor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(startFloor)),
              ButtonSegment(value: false, label: Text(destinationFloor)),
            ],
            selected: {_showStartingFloor},
            onSelectionChanged: (selection) =>
                _selectRouteFloor(selection.first),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _showStartingFloor ? 'Stage 1 of 2' : 'Stage 2 of 2',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          _showStartingFloor
              ? 'Follow the route to the elevator.'
              : 'Exit the elevator and follow the route to your destination.',
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  FloorMap? get _destinationFloorMap =>
      _floorMapRepository.getFloorMap(_destination.floor);

  bool get _isDestinationSupported =>
      _destination.building == 'Quadricentennial Building' &&
      _floorMapRepository.supportsNavigation(_destination.floor) &&
      _destination.entranceNodeIds.isNotEmpty;

  static bool _isMainEntrance(Destination destination) =>
      destination.name == 'Main Entrance' &&
      destination.floor == 'Ground Floor';

  // Main Entrance first, then grouped by floor, then alphabetical.
  List<_StartOption> get _startOptions {
    final destinations = DestinationViewModel.shared.allDestinations;
    final floorOrder = FloorMapRepository.allFloors;

    int floorRank(Destination destination) {
      final index = floorOrder.indexOf(destination.floor);
      return index < 0 ? floorOrder.length : index;
    }

    final options = destinations
        .where(
          (destination) =>
              destination.building == 'Quadricentennial Building' &&
              destination.entranceNodeIds.isNotEmpty &&
              _floorMapRepository.supportsNavigation(destination.floor) &&
              destination.id != _destination.id,
        )
        .map(_StartOption.new)
        .toList();

    options.sort((a, b) {
      final aMain = _isMainEntrance(a.destination) ? 0 : 1;
      final bMain = _isMainEntrance(b.destination) ? 0 : 1;
      if (aMain != bMain) return aMain.compareTo(bMain);

      final byFloor = floorRank(
        a.destination,
      ).compareTo(floorRank(b.destination));
      if (byFloor != 0) return byFloor;

      return a.destination.name.compareTo(b.destination.name);
    });

    return options;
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
    _destination = widget.destination;
    DestinationViewModel.shared.loadDestinations();

    // The Ground Floor Main Entrance is the default starting point. The
    // options are sorted with it first, so it is also the fallback pick.
    final options = _startOptions;
    _startOptionId = options.isNotEmpty ? options.first.destination.id : null;

    // The route is intentionally not calculated until the user taps
    // Find Route.
  }

  @override
  void dispose() {
    _mapController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _resetMap() {
    _mapController.value = Matrix4.identity();
  }

  void _clearRoute() {
    setState(() {
      _route = [];
      _firstLegRoute = [];
      _transitionLabel = null;
      _showStartingFloor = false;
      _routeCalculated = false;
      _navigationStarted = false;
    });

    _resetMap();
  }

  List<String> _departureNodeIds(Destination destination) {
    // The library has a designated exit separate from its entrance.
    if (destination.id == '7F_LIBRARY') {
      return const ['7F_LIBRARY_Exit'];
    }
    return destination.entranceNodeIds;
  }

  void _swapLocations() {
    final start = _selectedStart?.destination;
    if (start == null) return;

    final previousDestination = _destination;
    setState(() {
      _destination = start;
      _startOptionId = previousDestination.id;
      _route = [];
      _firstLegRoute = [];
      _showStartingFloor = false;
      _transitionLabel = null;
      _routeCalculated = false;
      _navigationStarted = false;
    });
    _resetMap();
  }

  void _handleRouteAction() {
    if (!_routeCalculated) {
      _calculateRoute();
      final hasRoute = _route.isNotEmpty;
      if (mounted) {
        setState(() {
          _routeCalculated = hasRoute;
          _navigationStarted = false;
        });
      }
      return;
    }

    if (!_navigationStarted) {
      setState(() => _navigationStarted = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final targetContext = _routeMapKey.currentContext;
        if (targetContext == null) return;
        Scrollable.ensureVisible(
          targetContext,
          alignment: 0.0,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
      });
    }
  }

  // Map-coordinate distance, not calibrated physical walking distance.
  double _walkingMapDistance(List<NavigationNode> route, FloorMap map) {
    var distance = 0.0;
    for (var i = 1; i < route.length; i++) {
      final dx = (route[i].x - route[i - 1].x) * map.width;
      final dy = (route[i].y - route[i - 1].y) * map.height;
      distance += math.sqrt(dx * dx + dy * dy);
    }
    return distance;
  }

  void _calculateRoute({bool silent = false}) {
    _suppressMessages = silent;
    final start = _selectedStart?.destination;
    final destination = _destination;

    if (start == null ||
        destination.entranceNodeIds.isEmpty ||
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
      final route = _navigationService.findShortestPathBetweenEntrances(
        startNodes,
        _departureNodeIds(start),
        destination.entranceNodeIds,
        mapWidth: destinationMap.width,
        mapHeight: destinationMap.height,
      );

      setState(() {
        _firstLegRoute = [];
        _showStartingFloor = false;
        _transitionLabel = null;
        _route = route;
      });

      _resetMap();

      if (route.isEmpty) {
        _showMessage('No available route found.');
      }

      return;
    }

    // Compare every configured elevator serving both floors.
    final transitions = _transitionRepository.findAll(
      start.floor,
      destination.floor,
    );

    if (transitions.isEmpty) {
      setState(() {
        _firstLegRoute = [];
        _showStartingFloor = false;
        _transitionLabel = null;
        _route = [];
      });
      _resetMap();
      _showMessage(
        'An elevator connection between ${start.floor} '
        'and ${destination.floor} has not been added yet.',
      );
      return;
    }

    var bestDistance = double.infinity;
    List<NavigationNode> bestFirstLeg = [];
    List<NavigationNode> bestSecondLeg = [];
    String? bestLabel;

    for (final transition in transitions) {
      final firstLeg = _navigationService.findShortestPathBetweenEntrances(
        startNodes,
        _departureNodeIds(start),
        [transition.fromNodeId],
        mapWidth: startMap.width,
        mapHeight: startMap.height,
      );

      final secondLeg = _navigationService.findShortestPathBetweenEntrances(
        destinationNodes,
        [transition.toNodeId],
        destination.entranceNodeIds,
        mapWidth: destinationMap.width,
        mapHeight: destinationMap.height,
      );

      // Discard candidates that cannot complete either walking leg.
      if (firstLeg.isEmpty || secondLeg.isEmpty) continue;

      final distance =
          _walkingMapDistance(firstLeg, startMap) +
          _walkingMapDistance(secondLeg, destinationMap);

      // Keep the first configured option in an exact tie.
      if (distance < bestDistance) {
        bestDistance = distance;
        bestFirstLeg = firstLeg;
        bestSecondLeg = secondLeg;
        bestLabel = transition.label;
      }
    }

    if (bestLabel == null) {
      setState(() {
        _firstLegRoute = [];
        _showStartingFloor = false;
        _transitionLabel = null;
        _route = [];
      });
      _resetMap();
      _showMessage('The selected cross-floor route is not available.');
      return;
    }

    setState(() {
      _firstLegRoute = bestFirstLeg;
      _showStartingFloor = true;
      _transitionLabel = bestLabel;
      _route = bestSecondLeg;
    });

    _resetMap();
  }

  void _showMessage(String message) {
    if (_suppressMessages) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildRouteMap() {
    final floorMap = _floorMapRepository.getFloorMap(_visibleFloor);
    if (!_isDestinationSupported || floorMap == null) {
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

    final nodes = _repository.getNodes(_visibleFloor);
    final visibleRoute = _viewingStartingFloor ? _firstLegRoute : _route;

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
                  aspectRatio: floorMap.aspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SvgPicture.asset(floorMap.assetPath, fit: BoxFit.contain),
                      IgnorePointer(
                        child: CustomPaint(
                          painter: RoutePainter(
                            route: visibleRoute,
                            debugNodes: nodes,
                            showDebugNodes: _showDebugNodes,
                            showDebugLabels: _showDebugLabels,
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
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.paleGreen,
                borderRadius: BorderRadius.circular(14),
              ),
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
        ],
      ),
    );
  }

  String _nodeName(String id, String floor) {
    for (final node in _repository.getNodes(floor)) {
      if (node.id == id && node.name != null) return node.name!;
    }
    for (final destination in DestinationViewModel.shared.allDestinations) {
      if (destination.floor == floor &&
          destination.entranceNodeIds.contains(id)) {
        return destination.name;
      }
    }

    for (final node in _repository.getNodes(floor)) {
      if (node.id == id) return node.name ?? node.id;
    }

    return id;
  }

  // Positive signed angles are right turns in SVG coordinates (Y down).
  double _turnAngle(
    NavigationNode a,
    NavigationNode b,
    NavigationNode c,
    FloorMap map,
  ) {
    final ax = (b.x - a.x) * map.width;
    final ay = (b.y - a.y) * map.height;
    final bx = (c.x - b.x) * map.width;
    final by = (c.y - b.y) * map.height;
    return math.atan2(ax * by - ay * bx, ax * bx + ay * by) * 180 / math.pi;
  }

  // Only simplify the written directions, never the actual route geometry.
  List<NavigationNode> _instructionNodes(List<NavigationNode> route) {
    final result = <NavigationNode>[];
    for (final node in route) {
      if (result.isEmpty ||
          result.last.x != node.x ||
          result.last.y != node.y) {
        result.add(node);
      }
    }
    return result;
  }

  List<Widget> _buildInstructions() {
    final start = _selectedStart?.destination;
    final destination = _destination;
    if (start == null || _route.isEmpty) return [];

    final steps = <Widget>[];
    var stepNumber = 1;

    void addStep(String instruction, IconData icon) {
      steps.add(
        _buildDirectionStep(
          number: '${stepNumber++}',
          instruction: instruction,
          icon: icon,
        ),
      );
    }

    void addWalkingLeg(
      List<NavigationNode> route,
      String floor,
      String endName,
    ) {
      final map = _floorMapRepository.getFloorMap(floor);
      if (map == null) return;
      final nodes = _instructionNodes(route);
      if (nodes.length < 2) return;

      final turns = <int, double>{};
      for (var i = 1; i < nodes.length - 1; i++) {
        final angle = _turnAngle(nodes[i - 1], nodes[i], nodes[i + 1], map);
        // Ignore shallow bends and group consecutive straight segments.
        if (angle.abs() >= 30) turns[i] = angle;
      }

      addStep(
        turns.isEmpty
            ? 'Follow the highlighted route to $endName.'
            : 'Follow the highlighted route to the first turn.',
        Icons.directions_walk_rounded,
      );

      final indices = turns.keys.toList();
      for (var i = 0; i < indices.length; i++) {
        final angle = turns[indices[i]]!;
        final String action;
        if (angle.abs() >= 150) {
          action = 'Make a U-turn';
        } else if (angle.abs() < 60) {
          action = angle > 0 ? 'Bear right' : 'Bear left';
        } else {
          action = angle > 0 ? 'Turn right' : 'Turn left';
        }
        final target = i == indices.length - 1 ? endName : 'the next turn';
        addStep(
          '$action and follow the route to $target.',
          Icons.directions_walk_rounded,
        );
      }
    }

    final crossFloor = _firstLegRoute.isNotEmpty;
    final initialRoute = crossFloor ? _firstLegRoute : _route;
    addStep(
      'Start at ${_nodeName(initialRoute.first.id, start.floor)}. '
      'Face along the highlighted route before walking.',
      Icons.my_location_rounded,
    );

    if (crossFloor) {
      final elevator = _nodeName(_firstLegRoute.last.id, start.floor);
      addWalkingLeg(_firstLegRoute, start.floor, elevator);
      addStep('Arrive at $elevator.', Icons.elevator_outlined);
      if (_transitionLabel != null) {
        addStep(_transitionLabel!, Icons.elevator_outlined);
      }
      addStep(
        'Exit the elevator on ${destination.floor} and face along '
        'the highlighted route for this floor.',
        Icons.directions_walk_rounded,
      );
    }

    final endName = _nodeName(_route.last.id, destination.floor);
    addWalkingLeg(_route, destination.floor, endName);
    addStep('Arrive at $endName.', Icons.flag_outlined);
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final destination = _destination;
    final options = _startOptions;

    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      appBar: AppBar(title: const Text('Navigation')),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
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
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR DESTINATION',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.place_rounded,
                              color: AppColors.primaryGreen,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  destination.name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _InfoLine(
                                  icon: Icons.apartment_outlined,
                                  label: destination.building,
                                ),
                                const SizedBox(height: 5),
                                _InfoLine(
                                  icon: Icons.layers_outlined,
                                  label: destination.floor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_isDestinationSupported) ...[
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Starting Location',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _selectedStart == null ? null : _swapLocations,
                      icon: const Icon(Icons.swap_vert),
                      label: const Text('Swap'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _StartLocationField(
                  options: options.map((option) => option.destination).toList(),
                  selected: _selectedStart?.destination,
                  onSelected: (destination) {
                    setState(() {
                      _startOptionId = destination.id;
                      _route = [];
                      _firstLegRoute = [];
                      _showStartingFloor = false;
                      _transitionLabel = null;
                      _routeCalculated = false;
                      _navigationStarted = false;
                    });
                    _resetMap();
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        _selectedStart == null || !_isDestinationSupported
                        ? null
                        : _handleRouteAction,
                    icon: Icon(
                      _routeCalculated
                          ? Icons.navigation_rounded
                          : Icons.route_rounded,
                    ),
                    label: Text(
                      _navigationStarted
                          ? 'Navigation Started'
                          : _routeCalculated
                          ? 'Start Navigation'
                          : 'Find Route',
                    ),
                  ),
                ),
                const SizedBox(height: 22),
              ],
              if (_routeCalculated && _route.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _clearRoute,
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Clear Route'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.border),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
              if (_routeCalculated && _route.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.alt_route_rounded,
                                color: AppColors.primaryGreen),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Your Route',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (_navigationStarted)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.lightGreen,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'In progress',
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _RoutePoint(
                          icon: Icons.my_location_rounded,
                          title: 'From',
                          name: _selectedStart?.destination.name ?? 'Unknown',
                          floor: _selectedStart?.destination.floor ?? 'Unknown',
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 11),
                          child: Container(
                            height: 18,
                            width: 2,
                            color: AppColors.lightGreen,
                          ),
                        ),
                        _RoutePoint(
                          icon: Icons.location_on_rounded,
                          title: 'To',
                          name: _destination.name,
                          floor: _destination.floor,
                        ),
                        if (_hasCrossFloorRoute && _transitionLabel != null) ...[
                          const Divider(height: 24),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.elevator_outlined,
                                  color: AppColors.primaryGreen),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _transitionLabel!,
                                  style: const TextStyle(
                                    color: AppColors.textDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  key: _routeMapKey,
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
                if (_hasCrossFloorRoute) _buildFloorSelector(),
                if (_showDebugNodes)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show node labels'),
                    value: _showDebugLabels,
                    onChanged: (value) {
                      setState(() {
                        _showDebugLabels = value;
                      });
                    },
                  ),
                _buildRouteMap(),
                if (_hasCrossFloorRoute) ...[
                  const SizedBox(height: 10),
                  Text(_transitionLabel ?? ''),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _selectRouteFloor(!_showStartingFloor),
                      icon: Icon(
                        _showStartingFloor
                            ? Icons.arrow_forward
                            : Icons.arrow_back,
                      ),
                      label: Text(
                        _showStartingFloor
                            ? 'View next floor'
                            : 'View previous floor',
                      ),
                    ),
                  ),
                ],
                if (_route.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      const _LegendItem(color: Colors.blue, label: 'Start'),
                      const _LegendItem(
                        color: AppColors.primaryGreen,
                        label: 'Route',
                      ),
                      _LegendItem(
                        color: Colors.red,
                        label: _viewingStartingFloor
                            ? 'Elevator'
                            : 'Destination',
                      ),
                      const _LegendItem(
                        color: Colors.orange,
                        label: 'Debug node',
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.format_list_numbered_rounded,
                                color: AppColors.primaryGreen, size: 24),
                            const SizedBox(width: 9),
                            const Expanded(
                              child: Text(
                                'Navigation Instructions',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                            if (_navigationStarted)
                              const Icon(Icons.navigation_rounded,
                                  color: AppColors.primaryGreen),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ..._buildInstructions(),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Routes use predefined map waypoints. Search for your '
                  'starting location, or keep the Main Entrance. Routes '
                  'between floors use Elevator 2 (Ground, 7th and 10th) '
                  'and Elevator 3 (all floors).',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
              if (_routeCalculated && _route.isNotEmpty) ...[
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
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
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primaryGreen),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _RoutePoint extends StatelessWidget {
  const _RoutePoint({
    required this.icon,
    required this.title,
    required this.name,
    required this.floor,
  });

  final IconData icon;
  final String title;
  final String name;
  final String floor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryGreen, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 2),
              Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(floor,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

/// Search field for the starting location. Typing filters the list, and the
/// suggestions open in a short scrollable panel instead of a full-screen menu.
class _StartLocationField extends StatefulWidget {
  const _StartLocationField({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<Destination> options;
  final Destination? selected;
  final ValueChanged<Destination> onSelected;

  @override
  State<_StartLocationField> createState() => _StartLocationFieldState();
}

class _StartLocationFieldState extends State<_StartLocationField> {
  static const double _maxMenuHeight = 240;

  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  static String _label(Destination destination) =>
      '${destination.name} · ${destination.floor}';

  String get _selectedLabel {
    final selected = widget.selected;
    return selected == null ? '' : _label(selected);
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _selectedLabel);
    _focusNode = FocusNode()..addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant _StartLocationField oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Keep the text in step when the start changes from outside (Swap).
    if (oldWidget.selected?.id != widget.selected?.id && !_focusNode.hasFocus) {
      _controller.text = _selectedLabel;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      // Select the current text so typing replaces it.
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    } else if (widget.selected != null) {
      // Drop half-typed text and show the chosen location again.
      _controller.text = _selectedLabel;
    }
  }

  static String _normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  Iterable<Destination> _filter(TextEditingValue value) {
    final query = _normalize(value.text);

    // Show everything while the field still holds the current selection.
    if (query.isEmpty || query == _normalize(_selectedLabel)) {
      return widget.options;
    }

    final words = query.split(' ');

    return widget.options.where((destination) {
      final text = _normalize(
        '${destination.name} ${destination.floor} ${destination.category}',
      );
      return words.every(text.contains);
    });
  }

  void _select(Destination destination) {
    _controller.text = _label(destination);
    _focusNode.unfocus();
    widget.onSelected(destination);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RawAutocomplete<Destination>(
          textEditingController: _controller,
          focusNode: _focusNode,
          optionsBuilder: _filter,
          displayStringForOption: _label,
          onSelected: _select,
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Starting location',
                hintText: 'Search a room, entrance or elevator',
                prefixIcon: const Icon(Icons.my_location_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    focusNode.requestFocus();
                  },
                ),
              ),
              onSubmitted: (_) {
                final matches = _filter(controller.value);
                if (matches.isNotEmpty) _select(matches.first);
              },
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            final list = options.toList();

            return Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Material(
                  elevation: 6,
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: _maxMenuHeight,
                      maxWidth: constraints.maxWidth,
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      shrinkWrap: true,
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final option = list[index];
                        final isSelected = option.id == widget.selected?.id;

                        return ListTile(
                          dense: true,
                          selected: isSelected,
                          leading: Icon(
                            _isMainEntrance(option)
                                ? Icons.door_front_door_outlined
                                : Icons.place_outlined,
                            color: AppColors.primaryGreen,
                          ),
                          title: Text(
                            option.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${option.floor} · ${option.category}',
                          ),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static bool _isMainEntrance(Destination destination) =>
      destination.name == 'Main Entrance' &&
      destination.floor == 'Ground Floor';
}
