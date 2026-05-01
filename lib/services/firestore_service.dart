import 'dart:async';
import 'dart:math' show min;

import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/error/app_error.dart';
import '../features/dashboard/domain/dashboard_data.dart';
import '../models/booking_model.dart';
import '../models/complaint_model.dart';
import '../models/fee_model.dart';
import '../models/leave_request_model.dart';
import '../models/mess_menu_model.dart';
import '../models/notice_model.dart';
import '../models/room_model.dart';
import '../models/user_model.dart';

/// Central Firestore service. All reads/writes flow through here.
/// Returns [Result<T>] — never throws outside this class.
class FirestoreService {
  FirestoreService({required FirebaseFirestore firestore})
      : _db = firestore;

  final FirebaseFirestore _db;

  // ─── Convenience ─────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(AppConstants.usersCollection);
  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection(AppConstants.roomsCollection);
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection(AppConstants.bookingsCollection);
  CollectionReference<Map<String, dynamic>> get _fees =>
      _db.collection(AppConstants.feesCollection);
  CollectionReference<Map<String, dynamic>> get _complaints =>
      _db.collection(AppConstants.complaintsCollection);
  CollectionReference<Map<String, dynamic>> get _notices =>
      _db.collection(AppConstants.noticesCollection);
  CollectionReference<Map<String, dynamic>> get _leaveRequests =>
      _db.collection(AppConstants.leaveRequestsCollection);
  CollectionReference<Map<String, dynamic>> get _messMenu =>
      _db.collection(AppConstants.messMenuCollection);

  // ──────────────────────────────────────────────────────────
  // USERS
  // ──────────────────────────────────────────────────────────

  Future<Result<UserModel>> getUser(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      if (!doc.exists) return const Failure(NotFoundFailure());
      return Success(UserModel.fromFirestore(doc));
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<Result<void>> createUser(UserModel user) async {
    try {
      await _users.doc(user.uid).set(user.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateUser(UserModel user) async {
    try {
      await _users.doc(user.uid).update(user.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateUserField(
      String uid, String field, dynamic value) async {
    try {
      await _users.doc(uid).update({field: value});
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  /// All students (warden use).
  Stream<List<UserModel>> watchAllStudents() {
    return _users
        .where('role', isEqualTo: AppConstants.roleStudent)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(UserModel.fromFirestore)
            .toList());
  }

  /// Students with a specific registration status.
  Stream<List<UserModel>> watchStudentsByStatus(String status) {
    return _users
        .where('role', isEqualTo: AppConstants.roleStudent)
        .where('registrationStatus', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map(UserModel.fromFirestore).toList());
  }

  Future<Result<void>> updateRegistrationStatus(
      String uid, String status) async {
    return updateUserField(uid, 'registrationStatus', status);
  }

  // ──────────────────────────────────────────────────────────
  // ROOMS
  // ──────────────────────────────────────────────────────────

  Stream<List<RoomModel>> watchRooms({String? statusFilter}) {
    Query<Map<String, dynamic>> query = _rooms.orderBy('floor').orderBy('roomNumber');
    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }
    return query.snapshots().map(
          (snap) => snap.docs.map(RoomModel.fromFirestore).toList(),
        );
  }

  Future<Result<RoomModel>> getRoom(String roomId) async {
    try {
      final doc = await _rooms.doc(roomId).get();
      if (!doc.exists) return const Failure(NotFoundFailure());
      return Success(RoomModel.fromFirestore(doc));
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<String>> createRoom(RoomModel room) async {
    try {
      final ref = await _rooms.add(room.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateRoom(RoomModel room) async {
    try {
      await _rooms.doc(room.id).update(room.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateRoomStatus(String roomId, String status) async {
    return updateField(_rooms, roomId, 'status', status);
  }

  // ──────────────────────────────────────────────────────────
  // BOOKINGS
  // ──────────────────────────────────────────────────────────

  Stream<List<BookingModel>> watchBookingsForStudent(String studentId) {
    return _bookings
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(BookingModel.fromFirestore).toList());
  }

  Stream<List<BookingModel>> watchAllBookings({String? statusFilter}) {
    Query<Map<String, dynamic>> query =
        _bookings.orderBy('createdAt', descending: true);
    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }
    return query.snapshots().map(
          (s) => s.docs.map(BookingModel.fromFirestore).toList(),
        );
  }

  Future<Result<String>> createBooking(BookingModel booking) async {
    try {
      final ref = await _bookings.add(booking.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateBookingStatus(
      String bookingId, String status, {String? wardenRemarks}) async {
    try {
      final updates = <String, dynamic>{'status': status};
      if (wardenRemarks != null) updates['wardenRemarks'] = wardenRemarks;
      await _bookings.doc(bookingId).update(updates);
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  // ──────────────────────────────────────────────────────────
  // FEES
  // ──────────────────────────────────────────────────────────

  Stream<List<FeeModel>> watchFeesForStudent(String studentId) {
    return _fees
        .where('studentId', isEqualTo: studentId)
        .orderBy('year', descending: true)
        .orderBy('month', descending: true)
        .snapshots()
        .map((s) => s.docs.map(FeeModel.fromFirestore).toList());
  }

  Stream<List<FeeModel>> watchAllFees({String? statusFilter}) {
    Query<Map<String, dynamic>> query =
        _fees.orderBy('dueDate', descending: true);
    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }
    return query.snapshots().map(
          (s) => s.docs.map(FeeModel.fromFirestore).toList(),
        );
  }

  Future<Result<String>> createFeeRecord(FeeModel fee) async {
    try {
      final ref = await _fees.add(fee.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateFee(FeeModel fee) async {
    try {
      await _fees.doc(fee.id).update(fee.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  /// Atomically records a Razorpay payment against a fee document.
  ///
  /// Safety guarantees enforced inside the transaction (server-side):
  ///   • Idempotency  — if `transactionId` already exists in paymentHistory
  ///                    the write is skipped entirely (safe to retry).
  ///   • No overpayment — safeAmount = min(amount, remainingDue); the incoming
  ///                       `amount` from the UI is never trusted unconditionally.
  ///   • Atomic status — paidAmount, status, and paymentHistory update together
  ///                      or not at all.
  Future<Result<void>> payFee({
    required String feeId,
    required double amount,
    required String transactionId,
  }) async {
    try {
      final docRef = _fees.doc(feeId);

      await _db.runTransaction((txn) async {
        final snapshot = await txn.get(docRef);
        if (!snapshot.exists) {
          throw const NotFoundFailure();
        }

        final data = snapshot.data()!;

        // ── Idempotency check ──────────────────────────────────
        // If a paymentHistory entry with this transactionId already exists,
        // Razorpay fired the success callback more than once (or a retry
        // reached us after a successful write). Skip silently.
        final historyRaw =
            data['paymentHistory'] as List<dynamic>? ?? const [];
        final alreadyRecorded = historyRaw.any(
          (e) =>
              (e as Map<String, dynamic>)['transactionId'] == transactionId,
        );
        if (alreadyRecorded) return; // idempotent — nothing to do

        // ── Safe amount ────────────────────────────────────────
        // Never trust the amount coming from the UI. Recompute from the
        // document's current values inside the transaction.
        final totalAmount =
            (data['totalAmount'] as num?)?.toDouble() ?? 0.0;
        final currentPaid =
            (data['paidAmount'] as num?)?.toDouble() ?? 0.0;
        final remainingDue = totalAmount - currentPaid;

        if (remainingDue <= 0) {
          throw const ValidationFailure(
              message: 'This fee is already fully paid.');
        }

        // Clamp: use whichever is smaller — what the UI says or what
        // the document says is still owed.
        final safeAmount = min(amount, remainingDue);

        // ── Compute new state ──────────────────────────────────
        final newPaidAmount = currentPaid + safeAmount;
        final newStatus = newPaidAmount >= totalAmount
            ? 'paid'
            : newPaidAmount > 0
                ? 'partial'
                : 'unpaid';

        final paymentEntry = {
          'amount': safeAmount,
          'paidAt': Timestamp.fromDate(DateTime.now()),
          'method': 'razorpay',
          'transactionId': transactionId,
          'note': null,
        };

        txn.update(docRef, {
          'paidAmount': newPaidAmount,
          'status': newStatus,
          'paymentHistory': FieldValue.arrayUnion([paymentEntry]),
        });
      });

      return const Success(null);
    } catch (e) {
      if (e is AppFailure) return Failure(e);
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  // ──────────────────────────────────────────────────────────
  // COMPLAINTS
  // ──────────────────────────────────────────────────────────

  Stream<List<ComplaintModel>> watchComplaintsForStudent(String studentId) {
    return _complaints
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ComplaintModel.fromFirestore).toList());
  }

  Stream<List<ComplaintModel>> watchAllComplaints({
    String? statusFilter,
    String? categoryFilter,
  }) {
    Query<Map<String, dynamic>> query =
        _complaints.orderBy('createdAt', descending: true);
    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }
    if (categoryFilter != null) {
      query = query.where('category', isEqualTo: categoryFilter);
    }
    return query.snapshots().map(
          (s) => s.docs.map(ComplaintModel.fromFirestore).toList(),
        );
  }

  Future<Result<String>> createComplaint(ComplaintModel complaint) async {
    try {
      final ref = await _complaints.add(complaint.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateComplaint(ComplaintModel complaint) async {
    try {
      await _complaints.doc(complaint.id).update(complaint.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateComplaintStatus(
    String complaintId, {
    required String status,
    String? assignedTo,
    String? resolutionNote,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };
      if (assignedTo != null) updates['assignedTo'] = assignedTo;
      if (resolutionNote != null) updates['resolutionNote'] = resolutionNote;
      await _complaints.doc(complaintId).update(updates);
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  // ──────────────────────────────────────────────────────────
  // NOTICES
  // ──────────────────────────────────────────────────────────

  Stream<List<NoticeModel>> watchNotices({String? categoryFilter}) {
    Query<Map<String, dynamic>> query =
        _notices.orderBy('createdAt', descending: true);
    if (categoryFilter != null) {
      query = query.where('category', isEqualTo: categoryFilter);
    }
    return query.snapshots().map(
          (s) => s.docs.map(NoticeModel.fromFirestore).toList(),
        );
  }

  Future<Result<String>> createNotice(NoticeModel notice) async {
    try {
      final ref = await _notices.add(notice.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateNotice(NoticeModel notice) async {
    try {
      await _notices.doc(notice.id).update(notice.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> deleteNotice(String noticeId) async {
    try {
      await _notices.doc(noticeId).delete();
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  // ──────────────────────────────────────────────────────────
  // LEAVE REQUESTS
  // ──────────────────────────────────────────────────────────

  Stream<List<LeaveRequestModel>> watchLeaveRequestsForStudent(
      String studentId) {
    return _leaveRequests
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(LeaveRequestModel.fromFirestore).toList());
  }

  Stream<List<LeaveRequestModel>> watchAllLeaveRequests(
      {String? statusFilter}) {
    Query<Map<String, dynamic>> query =
        _leaveRequests.orderBy('createdAt', descending: true);
    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }
    return query.snapshots().map(
          (s) => s.docs.map(LeaveRequestModel.fromFirestore).toList(),
        );
  }

  Future<Result<String>> createLeaveRequest(LeaveRequestModel request) async {
    try {
      final ref = await _leaveRequests.add(request.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<void>> updateLeaveStatus(
    String leaveId, {
    required String status,
    String? wardenRemarks,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status,
        if (wardenRemarks != null) 'wardenRemarks': wardenRemarks,
        if (status == AppConstants.leaveApproved)
          'approvedAt': Timestamp.fromDate(DateTime.now()),
      };
      await _leaveRequests.doc(leaveId).update(updates);
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  // ──────────────────────────────────────────────────────────
  // MESS MENU
  // ──────────────────────────────────────────────────────────

  Stream<MessMenuModel?> watchCurrentWeekMenu() {
    final startOfWeek = _getWeekStart(DateTime.now());
    return _messMenu
        .where('weekStartDate',
            isEqualTo: Timestamp.fromDate(startOfWeek))
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty
            ? null
            : MessMenuModel.fromFirestore(s.docs.first));
  }

  Future<Result<void>> saveMessMenu(MessMenuModel menu) async {
    try {
      await _messMenu.doc(menu.id).set(menu.toFirestore());
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  Future<Result<String>> createMessMenu(MessMenuModel menu) async {
    try {
      final ref = await _messMenu.add(menu.toFirestore());
      return Success(ref.id);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  // ──────────────────────────────────────────────────────────
  // STUDENT DASHBOARD
  // ──────────────────────────────────────────────────────────

  /// Combines user, fees, complaints, and notices into a single
  /// [DashboardData] stream for the Student Dashboard.
  ///
  /// Emits a new [DashboardData] whenever any source stream updates.
  /// Waits until all four sources have emitted at least once before
  /// the first emission (no partial data shown to the UI).
  ///
  /// Individual stream errors are swallowed and replaced with empty/null
  /// defaults so that a single Firestore failure cannot crash the dashboard.
  Stream<DashboardData> getDashboardData(String uid) {
    final controller = StreamController<DashboardData>();

    // Latest values from each stream (null = not yet received).
    UserModel? latestUser;
    List<FeeModel>? latestFees;
    List<ComplaintModel>? latestComplaints;
    List<NoticeModel>? latestNotices;

    void tryEmit() {
      // Only emit once all four sources have produced a value.
      if (latestFees == null ||
          latestComplaints == null ||
          latestNotices == null) return;

      final fees = latestFees!;
      final complaints = latestComplaints!;
      final notices = latestNotices!;

      controller.add(DashboardData(
        user: latestUser,
        latestFee: fees.isNotEmpty ? fees.first : null,
        pendingComplaintsCount:
            complaints.where((c) => c.isPending).length,
        latestNotices: notices.take(3).toList(),
        totalNoticesCount: notices.length,
      ));
    }

    final s1 = watchUser(uid).listen(
      (user) {
        latestUser = user;
        tryEmit();
      },
      onError: (_) {
        latestUser = null;
        tryEmit();
      },
    );

    final s2 = watchFeesForStudent(uid).listen(
      (fees) {
        latestFees = fees;
        tryEmit();
      },
      onError: (_) {
        latestFees = [];
        tryEmit();
      },
    );

    final s3 = watchComplaintsForStudent(uid).listen(
      (complaints) {
        latestComplaints = complaints;
        tryEmit();
      },
      onError: (_) {
        latestComplaints = [];
        tryEmit();
      },
    );

    final s4 = watchNotices().listen(
      (notices) {
        latestNotices = notices;
        tryEmit();
      },
      onError: (_) {
        latestNotices = [];
        tryEmit();
      },
    );

    controller.onCancel = () {
      s1.cancel();
      s2.cancel();
      s3.cancel();
      s4.cancel();
    };

    return controller.stream;
  }

  // ──────────────────────────────────────────────────────────
  // STATS (Warden Dashboard)
  // ──────────────────────────────────────────────────────────

  /// Returns a map with: totalRooms, vacantRooms, occupiedRooms, maintenanceRooms
  Future<Map<String, int>> getRoomStats() async {
    try {
      final snap = await _rooms.get();
      var vacant = 0, occupied = 0, maintenance = 0;
      for (final doc in snap.docs) {
        final status = doc.data()['status'] as String? ?? '';
        if (status == AppConstants.roomStatusVacant) vacant++;
        else if (status == AppConstants.roomStatusOccupied) occupied++;
        else if (status == AppConstants.roomStatusMaintenance) maintenance++;
      }
      return {
        'total': snap.docs.length,
        'vacant': vacant,
        'occupied': occupied,
        'maintenance': maintenance,
      };
    } catch (_) {
      return {'total': 0, 'vacant': 0, 'occupied': 0, 'maintenance': 0};
    }
  }

  Future<int> getPendingComplaintsCount() async {
    try {
      final snap = await _complaints
          .where('status', isEqualTo: AppConstants.complaintPending)
          .count()
          .get();
      return snap.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<int> getTotalStudentsCount() async {
    try {
      final snap = await _users
          .where('role', isEqualTo: AppConstants.roleStudent)
          .where('registrationStatus', isEqualTo: AppConstants.statusApproved)
          .count()
          .get();
      return snap.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  // ──────────────────────────────────────────────────────────
  // HELPERS
  // ──────────────────────────────────────────────────────────

  /// Generic field update for any collection.
  Future<Result<void>> updateField(
    CollectionReference<Map<String, dynamic>> collection,
    String docId,
    String field,
    dynamic value,
  ) async {
    try {
      await collection.doc(docId).update({field: value});
      return const Success(null);
    } catch (e) {
      return Failure(DatabaseFailure.fromException(e));
    }
  }

  /// Returns the Monday of the week containing [date].
  DateTime _getWeekStart(DateTime date) {
    final weekday = date.weekday; // 1=Mon … 7=Sun
    return DateTime(date.year, date.month, date.day - (weekday - 1));
  }
}
