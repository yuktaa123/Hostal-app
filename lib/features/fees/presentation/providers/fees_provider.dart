import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../models/fee_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/firestore_service.dart';

// ─── Stream Provider ──────────────────────────────────────────────────────────

/// Streams the current student's full fee history, ordered newest-first.
/// Throws if no authenticated user is present (router guard prevents this).
final feesStreamProvider = StreamProvider.autoDispose<List<FeeModel>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('User not authenticated');
  return ref.watch(firestoreServiceProvider).watchFeesForStudent(user.uid);
});

// ─── Payment Notifier ─────────────────────────────────────────────────────────

/// Manages the async state for a single Razorpay payment action.
///
/// Safety guarantees:
///   • Concurrent-call guard — a second `payFee` call while one is already
///     in-flight is rejected immediately; only one payment can be in-progress.
///   • try/catch/finally — loading state is *always* cleared in `finally`,
///     even if an unexpected exception escapes the service layer.
///   • Auto-reset — error state is cleared at the start of the next call so
///     the user can retry after a failure without manually resetting.
class FeesNotifier extends StateNotifier<AsyncValue<void>> {
  FeesNotifier(this._firestoreService) : super(const AsyncValue.data(null));

  final FirestoreService _firestoreService;

  // Guards against concurrent invocations (double-tap, retry race, etc.).
  bool _isProcessing = false;

  /// Records a confirmed Razorpay payment in Firestore via an atomic
  /// transaction. Returns `true` on success, `false` on failure.
  Future<bool> payFee({
    required String feeId,
    required double amount,
    required String transactionId,
  }) async {
    // Reject if a payment is already in-flight.
    if (_isProcessing) return false;

    _isProcessing = true;
    state = const AsyncValue.loading();

    try {
      final result = await _firestoreService.payFee(
        feeId: feeId,
        amount: amount,
        transactionId: transactionId,
      );

      return result.fold<bool>(
        onSuccess: (_) {
          state = const AsyncValue.data(null);
          return true;
        },
        onFailure: (f) {
          state = AsyncValue.error(f, StackTrace.current);
          return false;
        },
      );
    } catch (e, st) {
      // Catches any unexpected exception that escapes the service layer.
      state = AsyncValue.error(e, st);
      return false;
    } finally {
      // Always unblock the guard, even on unexpected errors.
      _isProcessing = false;
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final feesNotifierProvider =
    StateNotifierProvider.autoDispose<FeesNotifier, AsyncValue<void>>((ref) {
  return FeesNotifier(ref.watch(firestoreServiceProvider));
});
