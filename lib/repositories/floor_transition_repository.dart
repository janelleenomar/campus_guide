import '../models/floor_transition.dart';

class FloorTransitionRepository {
  // These links use the elevator nodes already present in the current
  // navigation data. More floor pairs can be added when their elevator
  // nodes are available.
  static const List<FloorTransition> transitions = [
    FloorTransition(
      fromFloor: '10th Floor',
      fromNodeId: 'W5',
      toFloor: '16th Floor',
      toNodeId: 'SF_EV1',
      label: 'Take Elevator (North) to the 16th Floor',
    ),
    FloorTransition(
      fromFloor: '16th Floor',
      fromNodeId: 'SF_EV1',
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
