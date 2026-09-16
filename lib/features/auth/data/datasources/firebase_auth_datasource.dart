import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/core/errors/exceptions.dart';
import 'package:christone/features/auth/data/models/user_model.dart';

class FirebaseAuthDatasource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthDatasource({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  /// Stream of Firebase auth state mapped to UserModel
  Stream<UserModel?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _getUserModel(firebaseUser.uid);
    });
  }

  /// Get current user model
  Future<UserModel?> get currentUser async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _getUserModel(firebaseUser.uid);
  }

  /// Sign in with email/password
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;

      // Update last login
      await _firestore.doc(FirestorePaths.userDoc(user.uid)).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });

      return (await _getUserModel(user.uid))!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Sign in failed', code: e.code);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  /// Create new account
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;

      await user.updateDisplayName(displayName.trim());

      final now = DateTime.now();
      final userModel = UserModel(
        uid: user.uid,
        email: email.trim(),
        displayName: displayName.trim(),
        createdAt: now,
        lastLoginAt: now,
      );

      // Create user document in Firestore
      await _firestore
          .doc(FirestorePaths.userDoc(user.uid))
          .set(userModel.toFirestore());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Sign up failed', code: e.code);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  /// Google Sign In
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException(message: 'Google sign-in was cancelled');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user!;

      // Check if user doc exists
      final docRef = _firestore.doc(FirestorePaths.userDoc(user.uid));
      final doc = await docRef.get();

      if (!doc.exists) {
        final now = DateTime.now();
        final userModel = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? '',
          photoUrl: user.photoURL,
          createdAt: now,
          lastLoginAt: now,
        );
        await docRef.set(userModel.toFirestore());
        return userModel;
      } else {
        await docRef.update({'lastLoginAt': FieldValue.serverTimestamp()});
        return (await _getUserModel(user.uid))!;
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Google sign-in failed', code: e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: e.toString());
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      throw AuthException(message: 'Sign out failed: ${e.toString()}');
    }
  }

  /// Password reset
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Password reset failed', code: e.code);
    }
  }

  /// Update profile
  Future<UserModel> updateProfile(UserModel userModel) async {
    try {
      await _firestore
          .doc(FirestorePaths.userDoc(userModel.uid))
          .update(userModel.toFirestore());
      return (await _getUserModel(userModel.uid))!;
    } catch (e) {
      throw AuthException(message: 'Profile update failed: ${e.toString()}');
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw const AuthException(message: 'No user signed in');

      // Delete Firestore doc first
      await _firestore.doc(FirestorePaths.userDoc(user.uid)).delete();
      // Then delete auth account
      await user.delete();
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: 'Account deletion failed: ${e.toString()}');
    }
  }

  /// Helper: Get UserModel from Firestore
  Future<UserModel?> _getUserModel(String uid) async {
    final doc = await _firestore.doc(FirestorePaths.userDoc(uid)).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromFirestore(doc);
  }
}
