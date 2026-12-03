import '../models/floor_transition.dart';

class FloorTransitionRepository {
  static const List<FloorTransition> transitions = [
    // Ground Floor <-> 10th Floor
    //
    // The elevator beside Iron Gym is a built elevator and
    // serves the 7th and 10th floors.
    FloorTransition(
      fromFloor: 'Ground Floor',
      fromNodeId: 'GF_EV_IG',
      toFloor: '10th Floor',
      toNodeId: 'W5',
      label: 'Take the elevator beside Iron Gym to the 10th Floor',
    ),
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'W5',
      toFloor: 'Ground Floor',
      toNodeId: 'GF_EV_IG',
      label: 'Take the elevator to the Ground Floor',
    ),

    // Ground Floor <-> 16th Floor
    //
    // The elevator beside Iron Gym is the Ground Floor elevator
    // that serves the 16th Floor.
    //
    // SF_EV2 is the built elevator on the 16th Floor.
    // SF_EV1 (North) is intentionally not used because it has
    // not been built.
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
    //
    // W5 represents the elevator lobby on the 10th Floor.
    // The valid 16th-floor elevator is SF_EV2.
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'W5',
      toFloor: '16th Floor',
      toNodeId: 'SF_EV2',
      label: 'Take the elevator to the 16th Floor',
    ),
    FloorTransition(
      fromFloor: '16th Floor',
      fromNodeId: 'SF_EV2',
      toFloor: '10th Floor',
      toNodeId: 'W5',
      label: 'Take the elevator to the 10th Floor',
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