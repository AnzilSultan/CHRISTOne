import 'dart:async';

import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/core/errors/exceptions.dart';
import 'package:christone/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Raw Firebase Auth + users/{uid} operations.
///
/// The auth state stream follows Firebase Auth and, for a signed-in account,
/// switches to a live snapshot listener on users/{uid}, so profile edits,
/// onboarding completion and budget changes propagate instantly.
class FirebaseAuthDatasource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  GoogleSignIn? _googleSignIn;

  FirebaseAuthDatasource({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn;

  GoogleSignIn get _google => _googleSignIn ??= GoogleSignIn(
        clientId: kIsWeb ? AppConstants.googleWebClientId : null,
        scopes: const ['email'],
      );

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _firestore.doc(FirestorePaths.userDoc(uid));

  /// Emits null when signed out, a [UserModel] whose `profileExists` is false
  /// when signed in without a profile document, and the live profile
  /// otherwise.
  Stream<UserModel?> get authStateChanges {
    late final StreamController<UserModel?> controller;
    StreamSubscription<User?>? authSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? docSub;

    void stopDocListener() {
      docSub?.cancel();
      docSub = null;
    }

    controller = StreamController<UserModel?>.broadcast(
      onListen: () {
        authSub = _auth.authStateChanges().listen(
          (firebaseUser) {
            stopDocListener();
            if (firebaseUser == null) {
              controller.add(null);
              return;
            }
            docSub = _userRef(firebaseUser.uid).snapshots().listen(
              (snapshot) {
                if (!snapshot.exists) {
                  controller.add(UserModel.fromFirebaseUser(firebaseUser));
                } else {
                  controller.add(UserModel.fromFirestore(snapshot));
                }
              },
              onError: controller.addError,
            );
          },
          onError: controller.addError,
        );
      },
      onCancel: () {
        authSub?.cancel();
        authSub = null;
        stopDocListener();
        controller.close();
      },
    );
    return controller.stream;
  }

  String? get currentUid => _auth.currentUser?.uid;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        // merge keeps this working even if the profile document is missing.
        await _userRef(user.uid).set(
          {'lastLoginAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true),
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Sign in failed', code: e.code);
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final User user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      user = credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Sign up failed', code: e.code);
    }

    final name = displayName.trim();
    try {
      await user.updateDisplayName(name);
    } catch (_) {
      // Non-fatal: Firestore is the source of truth for the display name.
    }

    // If this write fails the account still exists; the auth stream then
    // reports a user without a profile and onboarding creates it with merge.
    await _userRef(user.uid).set(
      UserModel.createMap(email: email.trim(), displayName: name),
      SetOptions(merge: true),
    );
  }

  Future<void> signInWithGoogle() async {
    final UserCredential credential;
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider()..addScope('email');
        credential = await _auth.signInWithPopup(provider);
      } else {
        final googleUser = await _google.signIn();
        if (googleUser == null) {
          throw const AuthException(message: 'Sign-in was cancelled', code: 'cancelled');
        }
        final googleAuth = await googleUser.authentication;
        credential = await _auth.signInWithCredential(
          GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Google sign-in failed', code: e.code);
    }

    final user = credential.user!;
    final ref = _userRef(user.uid);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      final email = user.email ?? '';
      final fallbackName = email.contains('@') ? email.split('@').first : 'Student';
      await ref.set(
        UserModel.createMap(
          email: email,
          displayName: (user.displayName ?? '').trim().isNotEmpty
              ? user.displayName!.trim()
              : fallbackName,
          photoUrl: user.photoURL,
        ),
      );
    } else {
      await ref.set(
        {'lastLoginAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    if (!kIsWeb) {
      try {
        await _google.signOut();
      } catch (_) {
        // Best effort; the Firebase session is already closed.
      }
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Password reset failed', code: e.code);
    }
  }

  /// Field-level profile update. Only the provided keys change.
  Future<void> updateProfile(String uid, Map<String, dynamic> fields) async {
    await _userRef(uid).set(
      {...fields, 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
    final name = fields['displayName'];
    final current = _auth.currentUser;
    if (name is String && name.trim().isNotEmpty && current?.uid == uid) {
      try {
        await current!.updateDisplayName(name.trim());
      } catch (_) {
        // Firestore holds the canonical name; Auth mirror is best effort.
      }
    }
  }

  /// Completes onboarding. Creates the profile document if it is missing so an
  /// account whose sign-up write failed can still finish setup.
  Future<void> completeOnboarding(String uid, Map<String, dynamic> fields) async {
    final ref = _userRef(uid);
    final snapshot = await ref.get();
    final current = _auth.currentUser;
    final data = <String, dynamic>{
      ...fields,
      'isOnboarded': true,
      'onboardedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!snapshot.exists) {
      final email = current?.email ?? '';
      data.addAll({
        ...UserModel.createMap(
          email: email,
          displayName: (fields['displayName'] as String?)?.trim().isNotEmpty == true
              ? (fields['displayName'] as String).trim()
              : (current?.displayName ?? email),
          photoUrl: current?.photoURL,
        ),
        ...fields,
        'isOnboarded': true,
      });
    }
    await ref.set(data, SetOptions(merge: true));
  }
}
