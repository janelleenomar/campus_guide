import '../models/floor_transition.dart';

class FloorTransitionRepository {
  // Every public elevator lists the node where it is entered on each floor it
  // serves. Elevator 2 serves up to the 12th floor and Elevator 3 serves up to
  // the 17th floor, so between them they cover Ground, 7th, 10th and 16th.
  //
  // Connections are generated for every pair of floors an elevator serves, in
  // both directions. To enable cross-floor routes on a new floor, add its
  // elevator entrance node here; nothing else needs to change.
  static const Map<String, Map<String, String>> _elevators = {
    'Elevator 2': {
      'Ground Floor': 'GF_EV_SS',
      '7th Floor': '7F_EV_LEFT_Door',
      '10th Floor': 'TF_EV2_Door',
    },
    'Elevator 3': {
      'Ground Floor': 'GF_EV_IG',
      '7th Floor': '7F_EV_RIGHT_Door',
      '10th Floor': 'TF_EV3_Door',
      '16th Floor': 'SF_EV2',
    },
  };

  static final List<FloorTransition> transitions = _buildTransitions();

  static List<FloorTransition> _buildTransitions() {
    final result = <FloorTransition>[];

    _elevators.forEach((elevator, stops) {
      for (final from in stops.entries) {
        for (final to in stops.entries) {
          if (from.key == to.key) continue;

          result.add(
            FloorTransition(
              fromFloor: from.key,
              fromNodeId: from.value,
              toFloor: to.key,
              toNodeId: to.value,
              label: 'Take $elevator to the ${to.key}',
            ),
          );
        }
      }
    });

    return result;
  }

  List<FloorTransition> findAll(String fromFloor, String toFloor) {
    return transitions.where((transition) {
      return transition.fromFloor == fromFloor && transition.toFloor == toFloor;
    }).toList();
  }

  FloorTransition? find(String fromFloor, String toFloor) {
    final matches = findAll(fromFloor, toFloor);
    return matches.isEmpty ? null : matches.first;
  }
}
