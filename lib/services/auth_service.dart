import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/error/app_error.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';
import 'firestore_service.dart';

/// Handles all Firebase Authentication operations.
/// Returns [Result<T>] — never throws.
class AuthService {
  AuthService({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirestoreService firestoreService,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _firestoreService = firestoreService;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirestoreService _firestoreService;

  // ─── Current User ────────────────────────────────────────

  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateStream => _auth.authStateChanges();
  bool get isSignedIn => _auth.currentUser != null;

  // ─── Email / Password ─────────────────────────────────────

  /// Sign in with email and password.
  Future<Result<UserModel>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        return const Failure(AuthFailure(message: 'Sign-in failed: no user returned.'));
      }

      final userResult = await _firestoreService.getUser(user.uid);
      return userResult;
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure.fromFirebase(e));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  /// Register a new student account.
  Future<Result<UserModel>> registerStudent({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? roomPreference,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return const Failure(AuthFailure(message: 'Registration failed.'));
      }

      await firebaseUser.updateDisplayName(name.trim());

      final user = UserModel(
        uid: firebaseUser.uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: AppConstants.roleStudent,
        registrationStatus: AppConstants.statusPending,
        createdAt: DateTime.now(),
        roomPreference: roomPreference,
      );

      final saveResult = await _firestoreService.createUser(user);
      return saveResult.map((_) => user);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure.fromFirebase(e));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  // ─── Google Sign-In ───────────────────────────────────────

  /// Sign in with Google (students only).
  Future<Result<UserModel>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Failure(
          AuthFailure(message: 'Google sign-in was cancelled.', code: 'canceled'),
        );
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.userCredential?.user ?? userCredential.user;

      if (firebaseUser == null) {
        return const Failure(AuthFailure(message: 'Google sign-in failed.'));
      }

      // Check if this is an existing user
      final existingResult = await _firestoreService.getUser(firebaseUser.uid);
      if (existingResult.isSuccess) {
        return existingResult;
      }

      // New user — create a student profile
      final newUser = UserModel(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'Student',
        email: firebaseUser.email ?? '',
        phone: '',
        role: AppConstants.roleStudent,
        registrationStatus: AppConstants.statusPending,
        createdAt: DateTime.now(),
        profilePicUrl: firebaseUser.photoURL,
      );

      final saveResult = await _firestoreService.createUser(newUser);
      return saveResult.map((_) => newUser);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure.fromFirebase(e));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  // ─── Password Reset ───────────────────────────────────────

  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure.fromFirebase(e));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null || user.email == null) {
        return const Failure(AuthFailure(message: 'No authenticated user found.'));
      }

      // Re-authenticate before changing password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure.fromFirebase(e));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  // ─── Sign Out ─────────────────────────────────────────────

  Future<Result<void>> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
      return const Success(null);
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  // ─── Update FCM Token ─────────────────────────────────────

  Future<void> updateFcmToken(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.updateUserField(uid, 'fcmToken', token);
    }
  }
}

// ─── Workaround: signInWithCredential may return UserCredential ───────────────
// The extension below handles the Firebase SDK's return type safely.
extension on UserCredential {
  UserCredential? get userCredential => null;
  User? get user => this.user;
}
