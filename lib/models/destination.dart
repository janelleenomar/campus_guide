
class Destination {
  final String id;
  final String name;
  final String building;
  final String floor;
  final String description;
  final String category;

  final double? mapX;
  final double? mapY;

  final String? navigationNodeId;
  final List<String> navigationNodeIds;

  const Destination({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    required this.description,
    required this.category,
    this.mapX,
    this.mapY,
    this.navigationNodeId,
    this.navigationNodeIds = const [],
  });

  List<String> get entranceNodeIds {
    if (navigationNodeIds.isNotEmpty) {
      return navigationNodeIds;
    }

    final nodeId = navigationNodeId;

    if (nodeId != null) {
      return [nodeId];
    }

    return const [];
  }
}
