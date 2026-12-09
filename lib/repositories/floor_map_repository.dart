import '../models/floor_map.dart';

class FloorMapRepository {
  static const Map<String, FloorMap> _floorMaps = {
    'Ground Floor': FloorMap(
      floorName: 'Ground Floor',
      assetPath: 'assets/maps/ground_floor.svg',
      width: 1225,
      height: 1483,
      supportsNavigation: true,
    ),
    '7th Floor': FloorMap(
      floorName: '7th Floor',
      assetPath: 'assets/maps/seventh_floor.svg',
      width: 800,
      height: 810,
      supportsNavigation: true,
    ),
    '10th Floor': FloorMap(
      floorName: '10th Floor',
      assetPath: 'assets/maps/tenth_floor.svg',
      width: 1570,
      height: 1620,
      supportsNavigation: true,
    ),
    '16th Floor': FloorMap(
      floorName: '16th Floor',
      assetPath: 'assets/maps/sixteenth_floor.svg',
      width: 674,
      height: 1808,
      supportsNavigation: true,
    ),
  };

  static const Map<String, String> _mapAssets = {
    'Ground Floor': 'assets/maps/ground_floor.svg',
    '7th Floor': 'assets/maps/seventh_floor.svg',
    '10th Floor': 'assets/maps/tenth_floor.svg',
    '16th Floor': 'assets/maps/sixteenth_floor.svg',
  };

  static const List<String> allFloors = [
    'Ground Floor',
    '7th Floor',
    '10th Floor',
    '16th Floor',
  ];

  FloorMap? getFloorMap(String floorName) {
    return _floorMaps[floorName];
  }

  String? getMapAsset(String floorName) {
    return _mapAssets[floorName];
  }

  bool isMapAvailable(String floorName) {
    return _mapAssets.containsKey(floorName);
  }

  bool supportsNavigation(String floorName) {
    return _floorMaps[floorName]?.supportsNavigation ?? false;
  }
}
