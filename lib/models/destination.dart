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
  });
}