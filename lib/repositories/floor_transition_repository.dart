
import '../models/floor_transition.dart';

class FloorTransitionRepository {
  static const List<FloorTransition> transitions = [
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
      label: 'Take the elevator beside Iron Gym to the 16th Floor',
    ),
    FloorTransition(
      fromFloor: '16th Floor',
      fromNodeId: 'SF_EV2',
      toFloor: 'Ground Floor',
      toNodeId: 'GF_EV_IG',
      label: 'Take the elevator to the Ground Floor',
    ),

    // 10th Floor <-> 16th Floor
    // Only Elevator 3 can service both floors.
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

  FloorTransition? find(String fromFloor, String toFloor) {
    for (final transition in transitions) {
      if (transition.fromFloor == fromFloor &&
          transition.toFloor == toFloor) {
        return transition;
      }
    }

    return null;
  }
}
