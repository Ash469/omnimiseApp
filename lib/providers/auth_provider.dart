import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart' as gsi;

final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<User?> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  AuthNotifier() : super(FirebaseAuth.instance.currentUser) {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      state = user;
    });
  }

  // Sign Up with Email & Password
  Future<void> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Sign In with Email & Password
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Sign In with Google
  Future<void> signInWithGoogle() async {
    try {
      // 0. Initialize (Required for v7 to set serverClientId)
      await gsi.GoogleSignIn.instance.initialize(
        serverClientId:
            '476569798336-mo8iejl7l7qm33ajedsid1i9e5fv2ft5.apps.googleusercontent.com',
      );

      // 1. Authenticate (Interactive flow)
      final gsi.GoogleSignInAccount googleUser =
          await gsi.GoogleSignIn.instance.authenticate();

      // 2. Get ID Token (Sync getter in v7)
      final gsi.GoogleSignInAuthentication googleAuth =
          googleUser.authentication;

      // 3. Get Access Token (Async via authorizationClient)
      final gsi.GoogleSignInClientAuthorization? authz = await googleUser
          .authorizationClient
          .authorizationForScopes(['email']); // Required scope

      if (authz == null) {
        throw 'Failed to get authorization token';
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authz.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      // google_sign_in throws platform exceptions on cancellation sometimes
      if (e.toString().contains('canceled')) {
        return;
      }
      throw 'An unknown error occurred: $e';
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await gsi.GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'invalid-email':
        return 'The email is invalid.';
      default:
        return 'Error: ${e.message}';
    }
  }
}
