import 'package:firebase_auth/firebase_auth.dart';

// ─── Base Failure ─────────────────────────────────────────────────────────────

/// Base class for all domain failures in HostelEase.
sealed class AppFailure {
  const AppFailure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppFailure($code): $message';
}

// ─── Concrete Failures ───────────────────────────────────────────────────────

/// Firebase Auth errors (wrong password, user not found, etc.)
final class AuthFailure extends AppFailure {
  const AuthFailure({required super.message, super.code});

  factory AuthFailure.fromFirebase(FirebaseAuthException e) {
    return AuthFailure(
      message: _authMessage(e.code),
      code: e.code,
    );
  }

  static String _authMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled. Contact the warden.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'popup-closed-by-user':
      case 'canceled':
        return 'Sign-in was cancelled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

/// Firestore / database errors.
final class DatabaseFailure extends AppFailure {
  const DatabaseFailure({required super.message, super.code});

  factory DatabaseFailure.fromException(Object e) {
    return DatabaseFailure(
      message: 'Database error: ${e.toString()}',
      code: 'database-error',
    );
  }
}

/// Firebase Storage errors.
final class StorageFailure extends AppFailure {
  const StorageFailure({required super.message, super.code});
}

/// Network / connectivity errors.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
    super.code = 'no-internet',
  });
}

/// Permission / authorisation errors.
final class PermissionFailure extends AppFailure {
  const PermissionFailure({
    super.message = 'You do not have permission to perform this action.',
    super.code = 'unauthorised',
  });
}

/// Validation errors raised before hitting Firebase.
final class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.message, super.code = 'validation'});
}

/// A requested resource (room, booking, etc.) was not found.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    super.message = 'The requested resource was not found.',
    super.code = 'not-found',
  });
}

/// Unexpected / unclassified errors.
final class UnknownFailure extends AppFailure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code = 'unknown',
  });

  factory UnknownFailure.fromException(Object e) {
    return UnknownFailure(
      message: 'Unexpected error: ${e.toString()}',
    );
  }
}

// ─── Result Type ──────────────────────────────────────────────────────────────

/// Simple Result<T> for service return types — avoids throwing exceptions
/// across the stack.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.failure);
  final AppFailure failure;
}

extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T get data => (this as Success<T>).data;
  AppFailure get failure => (this as Failure<T>).failure;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(data: final d) => onSuccess(d),
      Failure<T>(failure: final f) => onFailure(f),
    };
  }

  /// Map success data to a different type.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(data: final d) => Success(transform(d)),
      Failure<T>(failure: final f) => Failure(f),
    };
  }
}
