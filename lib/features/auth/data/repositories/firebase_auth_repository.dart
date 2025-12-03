import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_remote_data_source.dart';

/// Firebase-backed implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._remote);

  final FirebaseAuthRemoteDataSource _remote;

  @override
  Stream<User?> authStateChanges() => _remote.authStateChanges();

  @override
  Stream<AppUser?> currentUser$() => _remote.currentUser$();

  @override
  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String? displayName,
  }) {
    return _remote.registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return _remote.sendPasswordReset(email: email);
  }

  @override
  Future<AppUser> signInWithApple() => _remote.signInWithApple();

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _remote.signInWithEmail(email: email, password: password);
  }

  @override
  Future<AppUser> signInWithGoogle() => _remote.signInWithGoogle();

  @override
  Future<void> signOut() => _remote.signOut();
}




