import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'destination_viewmodel.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel._();

  static final AuthViewModel shared = AuthViewModel._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _auth.currentUser;

  // Fires on sign in, sign out, and profile updates (like display name).
  Stream<User?> get userChanges => _auth.userChanges();

  Future<bool> signIn({
    required String email,
    required String password,
  }) {
    return _run(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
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