import 'package:flutter/foundation.dart';

import '../models/destination.dart';
import '../repositories/destination_repository.dart';

class DestinationViewModel extends ChangeNotifier {
  static final DestinationViewModel shared = DestinationViewModel();
  final DestinationRepository _repository = DestinationRepository();

  List<Destination> _destinations = [];

  List<Destination> get allDestinations => List.unmodifiable(_destinations);

  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  Destination? _selectedDestination;

  List<Destination> get destinations {
    if (_searchQuery.isEmpty) {
      return _destinations;
    }

    return _destinations.where((destination) {
      return destination.name.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          destination.building.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
    }).toList();
  }

  Destination? get selectedDestination => _selectedDestination;

  void loadDestinations() {
    if (_destinations.isNotEmpty) {
      return;
    }

    _destinations = _repository.getDestinations();
  }

  void searchDestinations(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  void selectDestination(Destination destination) {
    _selectedDestination = destination;
    notifyListeners();
  }

  void clearSelection() {
    _selectedDestination = null;
    notifyListeners();
  }

  final Set<String> _savedDestinationIds = {};

  Set<String> get savedDestinationIds => Set.unmodifiable(_savedDestinationIds);

  bool isSaved(String destinationId) {
    return _savedDestinationIds.contains(destinationId);
  }

  void toggleSaved(String destinationId) {
    if (_savedDestinationIds.contains(destinationId)) {
      _savedDestinationIds.remove(destinationId);
    } else {
      _savedDestinationIds.add(destinationId);
    }

    notifyListeners();
  }

  List<Destination> get savedDestinations {
    return _destinations.where((destination) {
      return _savedDestinationIds.contains(destination.id);
    }).toList();
  }
}
