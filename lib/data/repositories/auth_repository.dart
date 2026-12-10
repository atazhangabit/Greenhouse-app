import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'seed_service.dart';

/// Login, registration and logout (Firebase Authentication, e-mail + password).
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get user => _auth.currentUser;

  /// Name for the screens: display name, or the part of the e-mail before "@".
  String get displayName {
    final u = _auth.currentUser;
    if (u == null) return '';
    final n = u.displayName;
    if (n != null && n.trim().isNotEmpty) return n.trim();
    return (u.email ?? '').split('@').first;
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// Creates the account, the user document and the default devices/settings.
  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await cred.user?.updateDisplayName(name.trim());
    await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': Timestamp.now(),
    });
    await SeedService().createDefaults();
  }

  Future<void> signOut() => _auth.signOut();

  /// Human-readable error text for the screen.
  static String message(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
        case 'invalid-login-credentials':
          return 'Wrong e-mail or password. Please try again.';
        case 'invalid-email':
          return 'Enter a valid e-mail address.';
        case 'email-already-in-use':
          return 'An account with this e-mail already exists.';
        case 'weak-password':
          return 'The password is too weak: use at least 6 characters.';
        case 'user-disabled':
          return 'This account is disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a little and try again.';
        case 'network-request-failed':
          return 'No internet connection. Check the network and try again.';
        case 'operation-not-allowed':
          return 'E-mail sign-in is not enabled in Firebase (Authentication > Sign-in method).';
        default:
          return 'Sign-in failed (${e.code}).';
      }
    }
    return 'Something went wrong: $e';
  }
}
