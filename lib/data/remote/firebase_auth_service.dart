import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  FirebaseAuthService._();

  static final FirebaseAuthService instance = FirebaseAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _syncLocal(cred.user!, rememberMe: rememberMe);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final UserCredential cred;
      if (kIsWeb) {
        cred = await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        final googleUser = await GoogleSignIn.instance.authenticate();
        final idToken = googleUser.authentication.idToken;
        cred = await _auth.signInWithCredential(
          GoogleAuthProvider.credential(idToken: idToken),
        );
      }
      await _syncLocal(cred.user!, rememberMe: true);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    } on GoogleSignInException {
      throw const AuthFailure('Google sign-in was cancelled or failed.');
    }
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());
      await _syncLocal(cred.user!, rememberMe: true, name: name.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  // ---------------------------------------------------------------------------
  // Keamanan akun
  // ---------------------------------------------------------------------------

  /// True kalau akun punya login email + password (bukan hanya Google).
  bool get hasPasswordProvider =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ??
      false;

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('You are not signed in.');
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  /// Mengambil status terbaru dari server, lalu mengembalikan status verifikasi.
  Future<bool> refreshEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> changePassword(
      {required String currentPassword, required String newPassword}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('You are not signed in.');
    try {
      await _reauthenticate(user, password: currentPassword);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_reauthMessage(e.code));
    } on GoogleSignInException {
      throw const AuthFailure('Google verification was cancelled.');
    }
  }

  /// Menghapus akun Firebase beserta data belajar di perangkat ini.
  /// Untuk akun email + password, [password] wajib diisi.
  Future<void> deleteAccount({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('You are not signed in.');
    final uid = user.uid;
    final email = user.email ?? '';
    try {
      await _reauthenticate(user, password: password);
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_reauthMessage(e.code));
    } on GoogleSignInException {
      throw const AuthFailure('Google verification was cancelled.');
    }
    await EnrollmentService.instance.deleteDataFor(uid);
    await LocalAuthService.instance.removeLocalAccount(email);
  }

  /// Firebase meminta login ulang sebelum aksi sensitif (ganti password, hapus akun).
  Future<void> _reauthenticate(User user, {String? password}) async {
    if (hasPasswordProvider) {
      if (password == null || password.isEmpty) {
        throw const AuthFailure('Enter your current password.');
      }
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(
            email: user.email ?? '', password: password),
      );
      return;
    }
    if (kIsWeb) {
      await user.reauthenticateWithPopup(GoogleAuthProvider());
    } else {
      final googleUser = await GoogleSignIn.instance.authenticate();
      await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(
            idToken: googleUser.authentication.idToken),
      );
    }
  }

  String _reauthMessage(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
        return 'Incorrect password.';
      case 'requires-recent-login':
        return 'Please sign in again, then try once more.';
      default:
        return _message(code);
    }
  }

  Future<void> _syncLocal(User user, {required bool rememberMe, String? name}) {
    final email = user.email ?? '';
    return LocalAuthService.instance.signInWithFirebaseUser(
      uid: user.uid,
      email: email,
      name: name ?? user.displayName ?? email.split('@').first,
      avatar: user.photoURL,
      rememberMe: rememberMe,
    );
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Sign-in failed. Please try again.';
    }
  }
}
