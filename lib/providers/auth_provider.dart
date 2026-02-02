import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/notification_service.dart';
import 'dart:io';

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider);
});

final appInitializedProvider = FutureProvider<void>((ref) async {
  await ref.read(authProvider.notifier).init();
});

class AuthNotifier extends StateNotifier<UserModel?> {
  final ApiService _api = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FirebaseAuthService _firebaseAuth = FirebaseAuthService();
  bool _isSigningUp = false;

  AuthNotifier() : super(null) {
    _listenToAuthChanges();
  }

  Future<void> init() async {
    await _checkAuth();
  }

  void _listenToAuthChanges() {
    _firebaseAuth.authStateChanges.listen((User? user) async {
      if (user != null) {
        try {
          final userData = await _api.getMe();
          state = userData;
          _registerFCMToken();
        } catch (e) {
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
      // 1. Check for backend token first (Custom Auth)
      final token = await _storage.read(key: 'backend_token');
      if (token != null) {
        final user = await _api.getMe();
        state = user;
        _registerFCMToken();
        return;
      }

      // 2. Fallback to Firebase Auth
      if (_firebaseAuth.isSignedIn()) {
        final user = await _api.getMe();
        state = user;
        _registerFCMToken();
      }
    } catch (e) {
      print("Check Auth Error: $e");
      // If Firebase user exists but backend user doesn't/token invalid, sync or logout
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser != null) {
        await _syncUserToBackend(firebaseUser);
      } else {
        state = null;
        // Ensure token is cleared if invalid
        await _storage.delete(key: 'backend_token');
      }
    }
  }

  Future<void> refreshUser() async {
    await _checkAuth();
  }

  // Register with Backend (triggers OTP)
  Future<void> registerWithBackend(
      String email, String password, Map<String, dynamic> details) async {
    _isSigningUp = true;
    try {
      await _api.register(
        email,
        password,
        details['fullName'],
        details['username'],
      );
      // Do not set state here. Verification needed.
    } catch (e) {
      throw e.toString();
    } finally {
      _isSigningUp = false;
    }
  }

  // Verify OTP (Completes Login)
  Future<void> verifyOtp(String email, String otp) async {
    try {
      await _api.verifyOtp(email, otp);
      // Token is saved by AuthService/ApiService. Now fetch user.
      final user = await _api.getMe();
      state = user;
      _registerFCMToken();
    } catch (e) {
      throw e.toString();
    }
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
      _registerFCMToken();
    } catch (e) {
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
    } catch (e) {
      throw e.toString();
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      final token = await NotificationService().getToken();
      if (token != null) {
        await _api.deleteFCMToken(token);
      }
    } catch (e) {
      print('Error deleting FCM token: $e');
    }

    try {
      await _firebaseAuth.signOut();
      await _api.logout();
      state = null;
    } catch (e) {
      state = null;
    }
  }

  Future<void> _registerFCMToken() async {
    try {
      final token = await NotificationService().getToken();
      if (token != null) {
        await _api.updateFCMToken(token, Platform.isIOS ? 'ios' : 'android');
      }
    } catch (e) {
      print('Register FCM Token error: $e');
    }
  }
}
