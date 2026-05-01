import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../models/leave_request_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/firestore_service.dart';

/// Streams the current student's leave requests.
final studentLeaveProvider =
    StreamProvider.autoDispose<List<LeaveRequestModel>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('User not authenticated');
  return ref
      .watch(firestoreServiceProvider)
      .watchLeaveRequestsForStudent(user.uid);
});

/// Manages the async state for creating a leave request.
class CreateLeaveNotifier extends StateNotifier<AsyncValue<void>> {
  CreateLeaveNotifier(this._firestoreService)
      : super(const AsyncValue.data(null));

  final FirestoreService _firestoreService;

  Future<bool> createLeaveRequest(LeaveRequestModel request) async {
    state = const AsyncValue.loading();
    try {
      final result = await _firestoreService.createLeaveRequest(request);
      return result.fold(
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
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final createLeaveProvider =
    StateNotifierProvider.autoDispose<CreateLeaveNotifier, AsyncValue<void>>(
        (ref) {
  return CreateLeaveNotifier(ref.watch(firestoreServiceProvider));
});
