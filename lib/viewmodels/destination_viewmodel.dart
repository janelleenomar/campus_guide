import 'dart:async';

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
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _savedSubscription;

  List<Destination> get allDestinations => List.unmodifiable(_destinations);

  String get searchQuery => _searchQuery;

  Destination? get selectedDestination => _selectedDestination;

  Set<String> get savedDestinationIds => Set.unmodifiable(_savedDestinationIds);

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

  /// Starts a live sync of the signed-in account's saved locations.
  ///
  /// The list is read from `users/{uid}/savedDestinations`, so each account
  /// sees only its own bookmarks, and a change made on one device shows up on
  /// the others. Safe to call more than once.
  Future<void> loadSavedDestinations() async {
    loadDestinations();

    final user = _auth.currentUser;

    if (user == null) {
      clearSavedForSignedOutUser();
      return;
    }

    // Already syncing this account.
    if (_savedUserId == user.uid && _savedSubscription != null) return;

    await _savedSubscription?.cancel();
    _savedSubscription = null;

    // Never show one account's bookmarks while another account loads.
    _savedDestinationIds.clear();
    _savedUserId = user.uid;
    _isLoadingSaved = true;
    notifyListeners();

    _savedSubscription = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('savedDestinations')
        .snapshots()
        .listen(
          (snapshot) {
            // Ignore updates that arrive after the account changed.
            if (_auth.currentUser?.uid != user.uid ||
                _savedUserId != user.uid) {
              return;
            }

            _savedDestinationIds
              ..clear()
              ..addAll(snapshot.docs.map((doc) => doc.id));
            _isLoadingSaved = false;
            notifyListeners();
          },
          onError: (Object error) {
            debugPrint('Saved destinations sync failed: $error');

            if (_savedUserId == user.uid) {
              _isLoadingSaved = false;
              notifyListeners();
            }
          },
        );
  }

  Future<void> toggleSaved(String destinationId) async {
    final user = _auth.currentUser;

    if (user == null) return;

    final wasSaved = _savedDestinationIds.contains(destinationId);

    // Update the screen right away; the live sync confirms it.
    if (wasSaved) {
      _savedDestinationIds.remove(destinationId);
    } else {
      _savedDestinationIds.add(destinationId);
    }

    notifyListeners();

    final userReference = _firestore.collection('users').doc(user.uid);
    final reference = userReference
        .collection('savedDestinations')
        .doc(destinationId);

    try {
      if (wasSaved) {
        await reference.delete();
      } else {
        final destination = getDestinationById(destinationId);
        await reference.set({
          'destinationId': destinationId,
          'destinationName': destination?.name ?? '',
          'category': destination?.category ?? '',
          'building': destination?.building ?? '',
          'floor': destination?.floor ?? '',
          'savedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (error) {
      debugPrint('Saving destination failed: $error');

      // Only roll back if this account is still the active account.
      if (_auth.currentUser?.uid == user.uid && _savedUserId == user.uid) {
        if (wasSaved) {
          _savedDestinationIds.add(destinationId);
        } else {
          _savedDestinationIds.remove(destinationId);
        }
        notifyListeners();
      }
      return;
    }

    // Keep the profile's sync time fresh. A failure here must not undo the
    // bookmark that was just saved.
    try {
      await userReference.set({
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? '',
        'name': user.displayName ?? '',
        'lastSyncedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Profile sync failed: $error');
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
    _savedSubscription?.cancel();
    _savedSubscription = null;
    _savedDestinationIds.clear();
    _savedUserId = null;
    _isLoadingSaved = false;
    notifyListeners();
  }
}
