import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/value_objects/user_role.dart';
import '../models/app_user_model.dart';

/// Low-level data source encapsulating Firebase Auth & Firestore calls.
class FirebaseAuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  Stream<AppUser?> currentUser$() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;

      final doc = await _usersCollection.doc(user.uid).get();
      if (!doc.exists) {
        final fallback = AppUserModel(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          role: UserRole.guest,
        );
        await _usersCollection.doc(user.uid).set(fallback.toJson());
        return fallback;
      }

      return AppUserModel.fromJson(doc.data()!, doc.id);
    });
  }

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _ensureUserDocument(credential.user!);
  }

  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String? displayName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    if (displayName != null && displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }
    return _ensureUserDocument(user);
  }

  Future<void> sendPasswordReset({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<AppUser> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in aborted');
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
      accessToken: googleAuth.accessToken,
    );

    final userCred = await _firebaseAuth.signInWithCredential(credential);
    return _ensureUserDocument(userCred.user!);
  }

  Future<AppUser> signInWithApple() async {
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );

    final userCred = await _firebaseAuth.signInWithCredential(oauthCredential);
    return _ensureUserDocument(userCred.user!);
  }

  Future<void> signOut() {
    return _firebaseAuth.signOut();
  }

  Future<AppUser> _ensureUserDocument(User user) async {
    final docRef = _usersCollection.doc(user.uid);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      final model = AppUserModel(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        role: UserRole.guest,
      );
      await docRef.set(model.toJson());
      return model;
    }

    return AppUserModel.fromJson(snapshot.data()!, snapshot.id);
  }
}




