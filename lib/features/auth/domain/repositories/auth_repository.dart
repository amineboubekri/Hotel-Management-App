import 'package:firebase_auth/firebase_auth.dart' show User;

import '../entities/app_user.dart';

/// Abstraction over authentication logic.
///
/// Implemented using Firebase Auth + Firestore in data layer.
abstract class AuthRepository {
  /// Emits the Firebase [User] whenever the authentication state changes.
  Stream<User?> authStateChanges();

  /// Emits the current [AppUser] (with role) whenever user or profile changes.
  Stream<AppUser?> currentUser$();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String? displayName,
  });

  Future<void> sendPasswordReset({required String email});

  Future<AppUser> signInWithGoogle();

  Future<AppUser> signInWithApple();

  Future<void> signOut();
}




