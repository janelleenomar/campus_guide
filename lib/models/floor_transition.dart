class FloorTransition {
  final String fromFloor;
  final String fromNodeId;
  final String toFloor;
  final String toNodeId;
  final String label;

  const FloorTransition({
    required this.fromFloor,
    required this.fromNodeId,
    required this.toFloor,
    required this.toNodeId,
    required this.label,
  });
}
