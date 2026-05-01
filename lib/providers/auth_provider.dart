import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/error/app_error.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

// ─── Firebase Instance Providers ──────────────────────────────────────────────

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final firebaseStorageProvider =
    Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

final firebaseMessagingProvider =
    Provider<FirebaseMessaging>((ref) => FirebaseMessaging.instance);

final googleSignInProvider =
    Provider<GoogleSignIn>((ref) => GoogleSignIn());

final localNotificationsProvider =
    Provider<FlutterLocalNotificationsPlugin>(
        (ref) => FlutterLocalNotificationsPlugin());

// ─── Service Providers ────────────────────────────────────────────────────────

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(firestore: ref.watch(firestoreProvider));
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(storage: ref.watch(firebaseStorageProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    messaging: ref.watch(firebaseMessagingProvider),
    localNotifications: ref.watch(localNotificationsProvider),
  );
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    googleSignIn: ref.watch(googleSignInProvider),
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

// ─── Auth State ───────────────────────────────────────────────────────────────

/// Streams the current Firebase [User] — null means signed out.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// Streams the current [UserModel] from Firestore — null if signed out or
/// document not yet created.
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(firestoreServiceProvider).watchUser(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Synchronous role lookup used in the router redirect guard.
/// Returns null while loading.
final currentUserRoleProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider).valueOrNull?.role;
});

// ─── Auth State Notifier ──────────────────────────────────────────────────────

/// Holds the async state of the most recent auth action (login, register, etc.)
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._authService) : super(const AsyncValue.data(null));

  final AuthService _authService;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final result = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (f) => state = AsyncValue.error(f, StackTrace.current),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await _authService.signInWithGoogle();
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (f) => state = AsyncValue.error(f, StackTrace.current),
    );
  }

  Future<void> registerStudent({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? roomPreference,
  }) async {
    state = const AsyncValue.loading();
    final result = await _authService.registerStudent(
      name: name,
      email: email,
      password: password,
      phone: phone,
      roomPreference: roomPreference,
    );
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (f) => state = AsyncValue.error(f, StackTrace.current),
    );
  }

  Future<void> sendPasswordReset(String email) async {
    state = const AsyncValue.loading();
    final result = await _authService.sendPasswordResetEmail(email);
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (f) => state = AsyncValue.error(f, StackTrace.current),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const AsyncValue.loading();
    final result = await _authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (f) => state = AsyncValue.error(f, StackTrace.current),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    final result = await _authService.signOut();
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (f) => state = AsyncValue.error(f, StackTrace.current),
    );
  }

  void reset() => state = const AsyncValue.data(null);
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
