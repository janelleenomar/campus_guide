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
