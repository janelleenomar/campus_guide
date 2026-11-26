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

    // Ground Floor destinations (navigation enabled)
    const Destination(
      id: '7',
      name: 'Kolor Haus',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Kolor Haus on the ground floor.',
      category: 'Facilities',
      mapX: 0.6722,
      mapY: 0.0964,
      navigationNodeId: 'GF_KH',
    ),
    const Destination(
      id: '8',
      name: 'Hangang K-Rameon',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Hangang K-Rameon on the ground floor.',
      category: 'Facilities',
      mapX: 0.0956,
      mapY: 0.2340,
      navigationNodeId: 'GF_HK',
    ),
    const Destination(
      id: '9',
      name: 'TUF',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'TUF on the ground floor.',
      category: 'Facilities',
      mapX: 0.2178,
      mapY: 0.2340,
      navigationNodeId: 'GF_TF',
    ),
    const Destination(
      id: '10',
      name: 'SSD Office',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'SSD Office on the ground floor.',
      category: 'Offices',
      mapX: 0.3444,
      mapY: 0.2340,
      navigationNodeId: 'GF_SS',
    ),
    const Destination(
      id: '11',
      name: 'Iron Gym',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Iron Gym on the ground floor.',
      category: 'Facilities',
      mapX: 0.7111,
      mapY: 0.2340,
      navigationNodeId: 'GF_IG',
    ),
    const Destination(
      id: '12',
      name: 'Clinic',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Clinic on the ground floor.',
      category: 'Facilities',
      mapX: 0.9189,
      mapY: 0.2340,
      navigationNodeId: 'GF_CL',
    ),
    const Destination(
      id: '13',
      name: 'Zip N Sip',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Zip N Sip on the ground floor.',
      category: 'Facilities',
      mapX: 0.5500,
      mapY: 0.5966,
      navigationNodeId: 'GF_ZS',
    ),
    const Destination(
      id: '14',
      name: 'Main Entrance',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Main Entrance of the building.',
      category: 'Facilities',
      mapX: 0.4778,
      mapY: 0.9270,
      navigationNodeId: 'GF_EN',
    ),
    const Destination(
      id: '15',
      name: 'Back Entrance',
      building: 'Quadricentennial Building',
      floor: 'Ground Floor',
      description: 'Back Entrance of the building.',
      category: 'Facilities',
      mapX: 0.0444,
      mapY: 0.1579,
      navigationNodeId: 'GF_BE',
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