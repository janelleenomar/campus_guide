import 'dart:math';
import '../models/navigation_node.dart';

class NavigationService {
  // Calculate distance using the selected floor's dimensions.
  double _distance(
    NavigationNode a,
    NavigationNode b,
    double mapWidth,
    double mapHeight,
  ) {
    final dx = (a.x - b.x) * mapWidth;
    final dy = (a.y - b.y) * mapHeight;

    return sqrt(dx * dx + dy * dy);
  }

  // Dijkstra's shortest-path algorithm.
  List<NavigationNode> findShortestPath(
    List<NavigationNode> nodes,
    String startId,
    String endId, {
    required double mapWidth,
    required double mapHeight,
  }) {
    final nodeMap = {
      for (final node in nodes) node.id: node,
    };

    if (!nodeMap.containsKey(startId) ||
        !nodeMap.containsKey(endId)) {
      return [];
    }

    final distances = <String, double>{
      for (final node in nodes) node.id: double.infinity,
    };

    final previous = <String, String>{};
    final unvisited = nodeMap.keys.toSet();

    distances[startId] = 0;

    while (unvisited.isNotEmpty) {
      final current = unvisited.reduce(
        (a, b) => distances[a]! <= distances[b]! ? a : b,
      );

      if (distances[current] == double.infinity) {
        break;
      }

      if (current == endId) {
        break;
      }

      unvisited.remove(current);

      final currentNode = nodeMap[current]!;

      for (final neighborId in currentNode.neighbors) {
        if (!unvisited.contains(neighborId)) {
          continue;
        }

        final neighbor = nodeMap[neighborId]!;

        final newDistance =
            distances[current]! +
            _distance(
              currentNode,
              neighbor,
              mapWidth,
              mapHeight,
            );

        if (newDistance < distances[neighborId]!) {
          distances[neighborId] = newDistance;
          previous[neighborId] = current;
        }
      }
    }

    // Return an empty route if the destination is unreachable.
    if (distances[endId] == double.infinity) {
      return [];
    }

    // Reconstruct the shortest path.
    final path = <NavigationNode>[];
    String? current = endId;

    while (current != null) {
      path.add(nodeMap[current]!);
      current = previous[current];
    }

    return path.reversed.toList();
  }
}