import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../models/complaint_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/firestore_service.dart';

/// Streams the current student's complaints.
final studentComplaintsProvider =
    StreamProvider.autoDispose<List<ComplaintModel>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('User not authenticated');
  return ref.watch(firestoreServiceProvider).watchComplaintsForStudent(user.uid);
});

/// Manages the async state for creating a new complaint.
class CreateComplaintNotifier extends StateNotifier<AsyncValue<void>> {
  CreateComplaintNotifier(this._firestoreService)
      : super(const AsyncValue.data(null));

  final FirestoreService _firestoreService;

  Future<bool> createComplaint(ComplaintModel complaint) async {
    state = const AsyncValue.loading();
    try {
      final result = await _firestoreService.createComplaint(complaint);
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

final createComplaintProvider =
    StateNotifierProvider.autoDispose<CreateComplaintNotifier, AsyncValue<void>>(
        (ref) {
  return CreateComplaintNotifier(ref.watch(firestoreServiceProvider));
});
