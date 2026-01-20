import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/firebase_auth_service.dart';

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<UserModel?> {
  final ApiService _api = ApiService();
  final FirebaseAuthService _firebaseAuth = FirebaseAuthService();
  bool _isSigningUp = false;

  AuthNotifier() : super(null) {
    _checkAuth();
    _listenToAuthChanges();
  }

  // Listen to Firebase auth state changes
  void _listenToAuthChanges() {
    _firebaseAuth.authStateChanges.listen((User? user) async {
      if (user != null) {
        // User is signed in, fetch user data from backend
        try {
          final userData = await _api.getMe();
          state = userData;
        } catch (e) {
          print('Error fetching user data: $e');
          // If user doesn't exist in backend, sync from Firebase
          // ONLY if we are not currently in a signup flow
          if (!_isSigningUp) {
            await _syncUserToBackend(user);
          }
        }
      } else {
        // User is signed out
        state = null;
      }
    });
  }

  Future<void> _checkAuth() async {
    try {
      if (_firebaseAuth.isSignedIn()) {
        final user = await _api.getMe();
        state = user;
      }
    } catch (e) {
      // If Firebase user exists but backend user doesn't, sync
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser != null) {
        await _syncUserToBackend(firebaseUser);
      } else {
        state = null;
      }
    }
  }

  Future<void> refreshUser() async {
    await _checkAuth();
  }

  // Sync Firebase user to backend
  Future<void> _syncUserToBackend(User firebaseUser,
      {String? password, String? username}) async {
    try {
      // Call backend endpoint to sync user
      await _api.syncFirebaseUser({
        'firebaseUid': firebaseUser.uid,
        'email': firebaseUser.email,
        'name': firebaseUser.displayName,
        'avatarUrl': firebaseUser.photoURL,
        'password': password,
        'username': username,
      });

      final userData = await _api.getMe();
      state = userData;
    } catch (e) {
      print('Error syncing user to backend: $e');
      throw e.toString();
    }
  }

  // Sign Up with Email/Password
  Future<void> signUp(
      String email, String password, Map<String, dynamic> details) async {
    _isSigningUp = true;
    try {
      // Create user in Firebase
      final userCredential =
          await _firebaseAuth.signUpWithEmailPassword(email, password);

      // Update display name
      await userCredential.user?.updateDisplayName(details['fullName']);

      // Sync to backend with password and username
      await _syncUserToBackend(
        userCredential.user!,
        password: password,
        username: details['username'],
      );
    } catch (e) {
      throw e.toString();
    } finally {
      _isSigningUp = false;
    }
  }

  // Sign In with Email/Password
  Future<void> signIn(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailPassword(email, password);
      // Auth state listener will handle fetching user data
    } catch (e) {
      throw e.toString();
    }
  }

  // Google Sign-In
  Future<void> signInWithGoogle() async {
    try {
      final userCredential = await _firebaseAuth.signInWithGoogle();
      if (userCredential == null) {
        throw 'Google Sign-In was cancelled';
      }
      // Auth state listener will handle fetching/syncing user data
    } catch (e) {
      throw e.toString();
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _api.logout(); // Clears secure storage/tokens
      state = null;
    } catch (e) {
      print('Error during sign out: $e');
      state = null; // Still clear state locally
    }
  }
}
