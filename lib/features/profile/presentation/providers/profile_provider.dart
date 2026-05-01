import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/firestore_service.dart';
import '../../../../models/user_model.dart';

/// Manages profile update state.
class ProfileNotifier extends StateNotifier<AsyncValue<void>> {
  ProfileNotifier(this._firestoreService) : super(const AsyncValue.data(null));

  final FirestoreService _firestoreService;

  Future<bool> updateProfile(UserModel user) async {
    state = const AsyncValue.loading();
    try {
      final result = await _firestoreService.updateUser(user);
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

final profileNotifierProvider =
    StateNotifierProvider.autoDispose<ProfileNotifier, AsyncValue<void>>((ref) {
  return ProfileNotifier(ref.watch(firestoreServiceProvider));
});
