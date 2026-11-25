import '../models/navigation_node.dart';

class NavigationRepository {
  static const List<NavigationNode> tenthFloorNodes = [
    NavigationNode(
      id: 'A',
      name: 'Classroom A',
      x: 0.1356,
      y: 0.3003,
      neighbors: ['W1'],
    ),
    NavigationNode(
      id: 'B',
      name: 'Classroom B',
      x: 0.8879,
      y: 0.3415,
      neighbors: ['W4'],
    ),
    NavigationNode(
      id: 'C',
      name: 'Classroom C',
      x: 0.5515,
      y: 0.8712,
      neighbors: ['W8'],
    ),
    NavigationNode(
      id: 'W1',
      name: 'Left-wing hallway',
      x: 0.2377,
      y: 0.2052,
      neighbors: ['A', 'W2'],
    ),
    NavigationNode(
      id: 'W2',
      name: 'North Hall',
      x: 0.5115,
      y: 0.2175,
      neighbors: ['W1', 'W3', 'W5'],
    ),
    NavigationNode(
      id: 'W3',
      name: 'Right-wing hallway',
      x: 0.7938,
      y: 0.2198,
      neighbors: ['W2', 'W4'],
    ),
    NavigationNode(
      id: 'W4',
      name: 'Classroom B entrance area',
      x: 0.7896,
      y: 0.3470,
      neighbors: ['W3', 'B'],
    ),
    NavigationNode(
      id: 'W5',
      name: 'Elevator lobby',
      x: 0.5200,
      y: 0.4863,
      neighbors: ['W2', 'W6'],
    ),
    NavigationNode(
      id: 'W6',
      name: 'South Hall entrance',
      x: 0.4646,
      y: 0.5254,
      neighbors: ['W5', 'W7'],
    ),
    NavigationNode(
      id: 'W7',
      name: 'Lower hallway',
      x: 0.4646,
      y: 0.7640,
      neighbors: ['W6', 'W8'],
    ),
    NavigationNode(
      id: 'W8',
      name: 'Classroom C entrance area',
      x: 0.4646,
      y: 0.7972,
      neighbors: ['W7', 'C'],
    ),
  ];

  static const Map<String, List<NavigationNode>> _floorNodes = {
    '10th Floor': tenthFloorNodes,
  };

  List<NavigationNode> getNodes(String floor) {
    return _floorNodes[floor] ?? const <NavigationNode>[];
  }
}
