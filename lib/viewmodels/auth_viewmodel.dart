import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'destination_viewmodel.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel._();

  static final AuthViewModel shared = AuthViewModel._();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription<User?>? _userSubscription;
  String? _syncedUid;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _auth.currentUser;

  // Fires on sign in, sign out, and profile updates (like display name).
  Stream<User?> get userChanges => _auth.userChanges();

  /// Keeps Firestore in step with whoever is signed in. Call once at startup.
  ///
  /// Every account, whether it just signed in, signed up, or was restored
  /// from a previous session, gets its own `users/{uid}` profile document and
  /// its own live `savedDestinations` list.
  void startSync() {
    _userSubscription ??= _auth.userChanges().listen(_onUserChanged);
  }

  Future<void> _onUserChanged(User? user) async {
    if (user == null) {
      _syncedUid = null;
      DestinationViewModel.shared.clearSavedForSignedOutUser();
      return;
    }

    final isNewSession = _syncedUid != user.uid;
    _syncedUid = user.uid;

    try {
      await _syncUserProfile(user, isNewSession: isNewSession);
    } catch (error) {
      // Authentication stays valid if Firestore is offline or rules reject it.
      debugPrint('Profile sync failed: $error');
    }

    if (isNewSession) {
      await DestinationViewModel.shared.loadSavedDestinations();
    }
  }

  Future<void> _syncUserProfile(User user, {required bool isNewSession}) async {
    final profile = _firestore.collection('users').doc(user.uid);

    final data = <String, dynamic>{
      'uid': user.uid,
      'email': user.email ?? '',
      'displayName': user.displayName ?? '',
      'name': user.displayName ?? '',
      'emailVerified': user.emailVerified,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastSyncedAt': FieldValue.serverTimestamp(),
    };

    if (isNewSession) {
      data['lastLoginAt'] = FieldValue.serverTimestamp();
    }

    final existingProfile = await profile.get();
    if (!existingProfile.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }

    await profile.set(data, SetOptions(merge: true));
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // The profile and saved locations sync from the auth listener.
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();

      // The auth listener writes the profile again once the name is set.
      final user = _auth.currentUser;
      if (user != null) {
        try {
          await _syncUserProfile(user, isNewSession: false);
        } catch (error) {
          debugPrint('Profile sync failed: $error');
        }
      }
    });
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() async {
      await _auth.sendPasswordResetEmail(email: email.trim());
    });
  }

  Future<void> signOut() async {
    _errorMessage = null;
    await _auth.signOut();
    DestinationViewModel.shared.clearSavedForSignedOutUser();
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _messageFor(e.code);
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
