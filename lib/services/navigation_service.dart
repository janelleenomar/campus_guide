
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

  // Calculate the total distance of a navigation path.
  double calculatePathDistance(
    List<NavigationNode> path, {
    required double mapWidth,
    required double mapHeight,
  }) {
    if (path.isEmpty) {
      return double.infinity;
    }

    double totalDistance = 0;

    for (int i = 0; i < path.length - 1; i++) {
      totalDistance += _distance(
        path[i],
        path[i + 1],
        mapWidth,
        mapHeight,
      );
    }

    return totalDistance;
  }

  // Find the shortest route between multiple possible entrances.
  List<NavigationNode> findShortestPathBetweenEntrances(
    List<NavigationNode> nodes,
    List<String> startIds,
    List<String> endIds, {
    required double mapWidth,
    required double mapHeight,
  }) {
    List<NavigationNode> bestPath = [];
    double bestDistance = double.infinity;

    for (final startId in startIds) {
      for (final endId in endIds) {
        final path = findShortestPath(
          nodes,
          startId,
          endId,
          mapWidth: mapWidth,
          mapHeight: mapHeight,
        );

        if (path.isEmpty) {
          continue;
        }

        final distance = calculatePathDistance(
          path,
          mapWidth: mapWidth,
          mapHeight: mapHeight,
        );

        if (distance < bestDistance) {
          bestDistance = distance;
          bestPath = path;
        }
      }
    }

    return bestPath;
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
