import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'user_profile_service.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _syncAuthProfileToFirestore(User? user) async {
    if (user == null || Firebase.apps.isEmpty) return;
    try {
      final db = FirebaseFirestore.instance;
      final photoUrl = user.photoURL?.trim() ?? '';
      final displayName = user.displayName?.trim() ?? '';
      final email = user.email?.trim() ?? '';
      final payload = <String, dynamic>{
        'uid': user.uid,
        if (displayName.isNotEmpty) 'displayName': displayName,
        if (email.isNotEmpty) 'email': email,
        if (photoUrl.isNotEmpty) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await db
          .collection('users')
          .doc(user.uid)
          .set(payload, SetOptions(merge: true));

      final handle = displayName.isNotEmpty
          ? (displayName.startsWith('@')
              ? displayName
              : '@${displayName.toLowerCase().replaceAll(RegExp(r'\s+'), '')}')
          : (email.isNotEmpty ? '@${email.split('@').first}' : '@member');
      await db.collection('leaderboard').doc(user.uid).set({
        'uid': user.uid,
        if (displayName.isNotEmpty) 'displayName': displayName,
        'username': handle,
        if (photoUrl.isNotEmpty) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current user
  User? get currentUser => _auth.currentUser;

  // ==========================================
  // GOOGLE SIGN-IN
  // ==========================================
  Future<UserCredential?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        final result = await _auth.signInWithPopup(googleProvider);
        await _syncAuthProfileToFirestore(result.user);
        return result;
      } else {
        final GoogleSignIn googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
        );
        try {
          final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
          if (googleUser == null) {
            // User canceled sign-in
            return null;
          }

          final GoogleSignInAuthentication googleAuth =
              await googleUser.authentication;

          if (googleAuth.idToken == null && googleAuth.accessToken == null) {
            throw Exception(
              'Google Sign-In did not return authentication tokens. '
              'Verify SHA-1 and OAuth client configuration in Firebase.',
            );
          }

          final OAuthCredential credential = GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          );

          final result = await _auth.signInWithCredential(credential);
          await _syncAuthProfileToFirestore(result.user);
          return result;
        } catch (e) {
          // Clear any cached half-authenticated Google session so next retry works cleanly.
          try {
            await googleSignIn.signOut();
          } catch (_) {}
          rethrow;
        }
      }
    } catch (e) {
      debugPrint('Error signing in with Google: $e');
      rethrow;
    }
  }

  // ==========================================
  // APPLE SIGN-IN
  // ==========================================
  Future<UserCredential?> signInWithApple() async {
    try {
      if (kIsWeb) {
        final OAuthProvider appleProvider = OAuthProvider('apple.com');
        appleProvider.addScope('email');
        appleProvider.addScope('name');
        final result = await _auth.signInWithPopup(appleProvider);
        await _syncAuthProfileToFirestore(result.user);
        return result;
      } else {
        final rawNonce = generateNonce();
        final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: rawNonce,
        );

        final OAuthCredential credential = OAuthProvider('apple.com').credential(
          idToken: appleCredential.identityToken,
          rawNonce: rawNonce,
        );

        final result = await _auth.signInWithCredential(credential);
        await _syncAuthProfileToFirestore(result.user);
        return result;
      }
    } catch (e) {
      debugPrint('Error signing in with Apple: $e');
      rethrow;
    }
  }

  // ==========================================
  // EMAIL & PASSWORD SIGN-IN
  // ==========================================
  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _syncAuthProfileToFirestore(cred.user);
    return cred;
  }

  // ==========================================
  // EMAIL & PASSWORD SIGN-UP
  // ==========================================
  Future<UserCredential> signUpWithEmailPassword(
    String email,
    String password, {
    String? displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (displayName != null && displayName.isNotEmpty) {
      await cred.user?.updateDisplayName(displayName);
      await cred.user?.reload();
    }
    await _syncAuthProfileToFirestore(_auth.currentUser ?? cred.user);
    return cred;
  }

  // ==========================================
  // PASSWORD RESET & CHANGE
  // ==========================================
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      return;
    }
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  // ==========================================
  // SIGN OUT
  // ==========================================
  Future<void> signOut() async {
    UserProfileService.instance.clearSessionCache();
    if (!kIsWeb) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }
}
