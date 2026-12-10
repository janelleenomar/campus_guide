class NavigationNode {
  final String id;
  final double x;
  final double y;
  final List<String> neighbors;
  final String? name;

  const NavigationNode({
    required this.id,
    required this.x,
    required this.y,
    required this.neighbors,
    this.name,
  });
}
