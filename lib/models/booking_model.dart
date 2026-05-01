import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a room booking in the `bookings/{bookingId}` collection.
class BookingModel {
  const BookingModel({
    required this.id,
    required this.studentId,
    required this.roomId,
    required this.checkInDate,
    required this.status,
    required this.createdAt,
    this.checkOutDate,
    this.roomNumber,
    this.studentName,
    this.wardenRemarks,
  });

  final String id;
  final String studentId;
  final String roomId;
  final DateTime checkInDate;
  final DateTime? checkOutDate;

  /// 'pending' | 'confirmed' | 'checked_in' | 'checked_out' | 'cancelled'
  final String status;

  final DateTime createdAt;

  // Denormalised for display convenience
  final String? roomNumber;
  final String? studentName;
  final String? wardenRemarks;

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCheckedIn => status == 'checked_in';
  bool get isCheckedOut => status == 'checked_out';
  bool get isCancelled => status == 'cancelled';

  // ─── Firestore Serialisation ─────────────────────────────

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      roomId: data['roomId'] as String? ?? '',
      checkInDate:
          (data['checkInDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkOutDate: (data['checkOutDate'] as Timestamp?)?.toDate(),
      status: data['status'] as String? ?? 'pending',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      roomNumber: data['roomNumber'] as String?,
      studentName: data['studentName'] as String?,
      wardenRemarks: data['wardenRemarks'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'studentId': studentId,
        'roomId': roomId,
        'checkInDate': Timestamp.fromDate(checkInDate),
        'checkOutDate':
            checkOutDate != null ? Timestamp.fromDate(checkOutDate!) : null,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
        'roomNumber': roomNumber,
        'studentName': studentName,
        'wardenRemarks': wardenRemarks,
      };

  BookingModel copyWith({
    String? id,
    String? studentId,
    String? roomId,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    String? status,
    DateTime? createdAt,
    String? roomNumber,
    String? studentName,
    String? wardenRemarks,
  }) =>
      BookingModel(
        id: id ?? this.id,
        studentId: studentId ?? this.studentId,
        roomId: roomId ?? this.roomId,
        checkInDate: checkInDate ?? this.checkInDate,
        checkOutDate: checkOutDate ?? this.checkOutDate,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        roomNumber: roomNumber ?? this.roomNumber,
        studentName: studentName ?? this.studentName,
        wardenRemarks: wardenRemarks ?? this.wardenRemarks,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
