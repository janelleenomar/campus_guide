
import '../models/floor_transition.dart';

class FloorTransitionRepository {
  static const List<FloorTransition> transitions = [
    // Ground Floor <-> 7th Floor
    FloorTransition(
      fromFloor: 'Ground Floor',
      fromNodeId: 'GF_EV_IG',
      toFloor: '7th Floor',
      toNodeId: '7F_EV_RIGHT_Door',
      label: 'Take Elevator 3 to the 7th Floor',
    ),
    FloorTransition(
      fromFloor: '7th Floor',
      fromNodeId: '7F_EV_RIGHT_Door',
      toFloor: 'Ground Floor',
      toNodeId: 'GF_EV_IG',
      label: 'Take Elevator 3 to the Ground Floor',
    ),

    // Ground Floor <-> 10th Floor
    FloorTransition(
      fromFloor: 'Ground Floor',
      fromNodeId: 'GF_EV_IG',
      toFloor: '10th Floor',
      toNodeId: 'TF_EV3_Door',
      label: 'Take Elevator 3 to the 10th Floor',
    ),
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'TF_EV3_Door',
      toFloor: 'Ground Floor',
      toNodeId: 'GF_EV_IG',
      label: 'Take Elevator 3 to the Ground Floor',
    ),

    // Ground Floor <-> 16th Floor
    FloorTransition(
      fromFloor: 'Ground Floor',
      fromNodeId: 'GF_EV_IG',
      toFloor: '16th Floor',
      toNodeId: 'SF_EV2',
      label: 'Take Elevator 3 to the 16th Floor',
    ),
    FloorTransition(
      fromFloor: '16th Floor',
      fromNodeId: 'SF_EV2',
      toFloor: 'Ground Floor',
      toNodeId: 'GF_EV_IG',
      label: 'Take Elevator 3 to the Ground Floor',
    ),

    // 7th Floor <-> 10th Floor via Elevator 2
    FloorTransition(
      fromFloor: '7th Floor',
      fromNodeId: '7F_EV_LEFT_Door',
      toFloor: '10th Floor',
      toNodeId: 'TF_EV2_Door',
      label: 'Take Elevator 2 to the 10th Floor',
    ),
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'TF_EV2_Door',
      toFloor: '7th Floor',
      toNodeId: '7F_EV_LEFT_Door',
      label: 'Take Elevator 2 to the 7th Floor',
    ),

    // 7th Floor <-> 10th Floor via Elevator 3
    FloorTransition(
      fromFloor: '7th Floor',
      fromNodeId: '7F_EV_RIGHT_Door',
      toFloor: '10th Floor',
      toNodeId: 'TF_EV3_Door',
      label: 'Take Elevator 3 to the 10th Floor',
    ),
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'TF_EV3_Door',
      toFloor: '7th Floor',
      toNodeId: '7F_EV_RIGHT_Door',
      label: 'Take Elevator 3 to the 7th Floor',
    ),

    // 7th Floor <-> 16th Floor
    FloorTransition(
      fromFloor: '7th Floor',
      fromNodeId: '7F_EV_RIGHT_Door',
      toFloor: '16th Floor',
      toNodeId: 'SF_EV2',
      label: 'Take Elevator 3 to the 16th Floor',
    ),
    FloorTransition(
      fromFloor: '16th Floor',
      fromNodeId: 'SF_EV2',
      toFloor: '7th Floor',
      toNodeId: '7F_EV_RIGHT_Door',
      label: 'Take Elevator 3 to the 7th Floor',
    ),

    // 10th Floor <-> 16th Floor
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'TF_EV3_Door',
      toFloor: '16th Floor',
      toNodeId: 'SF_EV2',
      label: 'Take Elevator 3 to the 16th Floor',
    ),
    FloorTransition(
      fromFloor: '16th Floor',
      fromNodeId: 'SF_EV2',
      toFloor: '10th Floor',
      toNodeId: 'TF_EV3_Door',
      label: 'Take Elevator 3 to the 10th Floor',
    ),
  ];

  List<FloorTransition> findAll(
    String fromFloor,
    String toFloor,
  ) {
    return transitions.where((transition) {
      return transition.fromFloor == fromFloor &&
          transition.toFloor == toFloor;
    }).toList();
  }

  FloorTransition? find(String fromFloor, String toFloor) {
    final matches = findAll(fromFloor, toFloor);
    return matches.isEmpty ? null : matches.first;
  }
}
