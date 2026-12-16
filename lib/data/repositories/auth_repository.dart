import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Future<User> signInWithGoogle();
  Future<void> signOut();
  User? get currentUser;
}

/// Demo repository used in tests so widget/unit tests do not require Firebase.
class MockAuthRepository implements AuthRepository {
  User? _mockUser;

  @override
  User? get currentUser => _mockUser;

  @override
  Future<User> signInWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 300));
    throw const AuthException(
      'Google Sign-In is mocked in tests. Use FirebaseGoogleAuthRepository in the app.',
    );
  }

  @override
  Future<void> signOut() async {
    _mockUser = null;
  }
}

/// Firebase Google Sign-In repository.
///
/// - On Web: uses FirebaseAuth.signInWithPopup(GoogleAuthProvider()) directly.
/// - On Android/iOS: uses google_sign_in v7 + FirebaseAuth.signInWithCredential.
class FirebaseGoogleAuthRepository implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final String? serverClientId;

  FirebaseGoogleAuthRepository({
    FirebaseAuth? firebaseAuth,
    this.serverClientId,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Future<User> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile');

        final userCredential =
            await _firebaseAuth.signInWithPopup(googleProvider);
        final user = userCredential.user;
        if (user == null) {
          throw const AuthException('Google Sign-In was cancelled.');
        }
        return user;
      }

      // Android / iOS / Desktop
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(serverClientId: serverClientId);

      final GoogleSignInAccount account = await googleSignIn.authenticate();
      final GoogleSignInAuthentication auth = account.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthException('Google Sign-In failed.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        throw const AuthException('Google Sign-In was cancelled.');
      }
      throw AuthException(e.message ?? 'Google Sign-In failed.');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw const AuthException('Google Sign-In failed. Please try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        final googleSignIn = GoogleSignIn.instance;
        await googleSignIn.initialize(serverClientId: serverClientId);
        await googleSignIn.signOut();
      }
      await _firebaseAuth.signOut();
    } catch (_) {
      await _firebaseAuth.signOut();
    }
  }
}