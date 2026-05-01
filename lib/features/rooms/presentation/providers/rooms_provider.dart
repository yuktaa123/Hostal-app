import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../models/booking_model.dart';
import '../../../../models/room_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/firestore_service.dart';

/// Streams all rooms.
final roomsStreamProvider = StreamProvider.autoDispose<List<RoomModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchRooms();
});

/// Streams rooms filtered by status.
final filteredRoomsProvider = StreamProvider.autoDispose
    .family<List<RoomModel>, String?>((ref, statusFilter) {
  return ref
      .watch(firestoreServiceProvider)
      .watchRooms(statusFilter: statusFilter);
});

/// Manages room booking state.
class BookRoomNotifier extends StateNotifier<AsyncValue<void>> {
  BookRoomNotifier(this._firestoreService) : super(const AsyncValue.data(null));

  final FirestoreService _firestoreService;

  Future<bool> bookRoom({
    required String studentId,
    required String roomId,
    required String roomNumber,
    required String studentName,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    state = const AsyncValue.loading();
    try {
      final booking = BookingModel(
        id: '',
        studentId: studentId,
        roomId: roomId,
        checkInDate: checkInDate,
        checkOutDate: checkOutDate,
        status: 'pending',
        createdAt: DateTime.now(),
        roomNumber: roomNumber,
        studentName: studentName,
      );

      final result = await _firestoreService.createBooking(booking);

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

final bookRoomProvider =
    StateNotifierProvider.autoDispose<BookRoomNotifier, AsyncValue<void>>(
        (ref) {
  return BookRoomNotifier(ref.watch(firestoreServiceProvider));
});
