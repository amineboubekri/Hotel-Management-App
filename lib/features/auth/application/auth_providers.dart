import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/firebase_auth_remote_data_source.dart';
import '../data/repositories/firebase_auth_repository.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';

/// Provides the [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = FirebaseAuthRemoteDataSource();
  return FirebaseAuthRepository(remote);
});

/// Stream of the authenticated domain user (includes role).
final appUserStreamProvider = StreamProvider<AppUser?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.currentUser$();
});

/// Simple sign-in controller using Riverpod.
class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    // Initial value mirrors the current user stream but as a snapshot.
    final repo = ref.read(authRepositoryProvider);
    return repo.currentUser$().first;
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(
      () => repo.signInWithEmail(email: email, password: password),
    );
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String? displayName,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(
      () => repo.registerWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      ),
    );
  }

  Future<void> sendPasswordReset({required String email}) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.sendPasswordReset(email: email);
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(repo.signInWithGoogle);
  }

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(repo.signInWithApple);
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    await repo.signOut();
    state = const AsyncData<AppUser?>(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);




