class FloorMap {
  final String floorName;
  final String assetPath;
  final double width;
  final double height;
  final bool supportsNavigation;

  const FloorMap({
    required this.floorName,
    required this.assetPath,
    required this.width,
    required this.height,
    this.supportsNavigation = false,
  });

  double get aspectRatio => width / height;
}
