import '../models/destination.dart';

class DestinationRepository {
  final List<Destination> _destinations = [
    const Destination(
      id: '1',
      name: 'Library',
      building: 'Main Building',
      floor: '2nd Floor',
      description: 'A place for studying and reading.',
      category: 'Facilities',
    ),
    const Destination(
      id: '2',
      name: 'Registrar Office',
      building: 'Main Building',
      floor: 'Ground Floor',
      description: 'Handles student records and enrollment.',
      category: 'Offices',
    ),
    const Destination(
      id: '3',
      name: 'Computer Laboratory',
      building: 'Computer Studies Building',
      floor: '3rd Floor',
      description: 'A laboratory for computer-related classes.',
      category: 'Classrooms',
    ),

    // Experimental 10th Floor destinations
    const Destination(
      id: '4',
      name: 'Classroom A',
      building: 'Quadricentennial Building',
      floor: '10th Floor',
      description: 'Experimental navigation destination A.',
      category: 'Classrooms',
      mapX: 0.1356,
      mapY: 0.3003,
      navigationNodeId: 'A',
    ),
    const Destination(
      id: '5',
      name: 'Classroom B',
      building: 'Quadricentennial Building',
      floor: '10th Floor',
      description: 'Experimental navigation destination B.',
      category: 'Classrooms',
      mapX: 0.8879,
      mapY: 0.3415,
      navigationNodeId: 'B',
    ),
    const Destination(
      id: '6',
      name: 'Classroom C',
      building: 'Quadricentennial Building',
      floor: '10th Floor',
      description: 'Experimental navigation destination C.',
      category: 'Classrooms',
      mapX: 0.5515,
      mapY: 0.8712,
      navigationNodeId: 'C',
    ),
  ];

  List<Destination> getDestinations() {
    return List.unmodifiable(_destinations);
  }

  Destination? getDestinationById(String id) {
    for (final destination in _destinations) {
      if (destination.id == id) {
        return destination;
      }
    }
    return null;
  }
}
