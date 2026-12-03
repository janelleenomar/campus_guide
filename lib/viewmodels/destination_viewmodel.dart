import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/destination.dart';
import '../repositories/destination_repository.dart';

class DestinationViewModel extends ChangeNotifier {
  static final DestinationViewModel shared = DestinationViewModel();

  final DestinationRepository _repository = DestinationRepository();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Destination> _destinations = [];
  final Set<String> _savedDestinationIds = {};
  final List<String> _recentDestinationIds = [];

  String _searchQuery = '';
  Destination? _selectedDestination;
  String? _savedUserId;
  bool _isLoadingSaved = false;

  List<Destination> get allDestinations => List.unmodifiable(_destinations);

  String get searchQuery => _searchQuery;

  Destination? get selectedDestination => _selectedDestination;

  Set<String> get savedDestinationIds =>
      Set.unmodifiable(_savedDestinationIds);

  bool get isLoadingSaved => _isLoadingSaved;

  List<Destination> get destinations {
    final query = _searchQuery.toLowerCase();

    if (query.isEmpty) return _destinations;

    return _destinations.where((destination) {
      return [
        destination.name,
        destination.building,
        destination.floor,
        destination.description,
        destination.category,
      ].any((field) => field.toLowerCase().contains(query));
    }).toList();
  }

  List<Destination> get savedDestinations {
    return _destinations.where((destination) {
      return _savedDestinationIds.contains(destination.id);
    }).toList();
  }

  List<Destination> get recentDestinations {
    return _recentDestinationIds
        .map(getDestinationById)
        .whereType<Destination>()
        .toList();
  }

  void loadDestinations() {
    if (_destinations.isNotEmpty) return;
    _destinations = _repository.getDestinations();
    notifyListeners();
  }

  Future<void> loadSavedDestinations() async {
    loadDestinations();

    final user = _auth.currentUser;

    if (user == null) {
      _savedDestinationIds.clear();
      _savedUserId = null;
      notifyListeners();
      return;
    }

    if (_savedUserId == user.uid && _savedDestinationIds.isNotEmpty) {
      return;
    }

    _savedUserId = user.uid;
    _isLoadingSaved = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('savedDestinations')
          .get();

      _savedDestinationIds
        ..clear()
        ..addAll(snapshot.docs.map((doc) => doc.id));
    } catch (_) {
      // Keep the app usable even when Firestore is temporarily unavailable.
      _savedDestinationIds.clear();
    } finally {
      _isLoadingSaved = false;
      notifyListeners();
    }
  }

  Future<void> toggleSaved(String destinationId) async {
    final user = _auth.currentUser;

    if (user == null) return;

    final wasSaved = _savedDestinationIds.contains(destinationId);

    if (wasSaved) {
      _savedDestinationIds.remove(destinationId);
    } else {
      _savedDestinationIds.add(destinationId);
    }

    notifyListeners();

    final reference = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('savedDestinations')
        .doc(destinationId);

    try {
      if (wasSaved) {
        await reference.delete();
      } else {
        await reference.set({
          'destinationId': destinationId,
          'savedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      // Roll back the local change if Firestore did not save it.
      if (wasSaved) {
        _savedDestinationIds.add(destinationId);
      } else {
        _savedDestinationIds.remove(destinationId);
      }
      notifyListeners();
    }
  }

  bool isSaved(String destinationId) {
    return _savedDestinationIds.contains(destinationId);
  }

  void recordRecent(Destination destination) {
    _recentDestinationIds.remove(destination.id);
    _recentDestinationIds.insert(0, destination.id);

    if (_recentDestinationIds.length > 5) {
      _recentDestinationIds.removeLast();
    }

    notifyListeners();
  }

  void searchDestinations(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  void selectDestination(Destination destination) {
    _selectedDestination = destination;
    recordRecent(destination);
  }

  void clearSelection() {
    _selectedDestination = null;
    notifyListeners();
  }

  Destination? getDestinationById(String id) {
    for (final destination in _destinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  void clearSavedForSignedOutUser() {
    _savedDestinationIds.clear();
    _savedUserId = null;
    notifyListeners();
  }
}
