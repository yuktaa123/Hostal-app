import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a leave/outing request in the `leaveRequests/{leaveId}` collection.
class LeaveRequestModel {
  const LeaveRequestModel({
    required this.id,
    required this.studentId,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.wardenRemarks,
    this.studentName,
    this.roomNumber,
    this.approvedAt,
  });

  final String id;
  final String studentId;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;

  /// 'pending' | 'approved' | 'rejected'
  final String status;

  final DateTime createdAt;
  final String? wardenRemarks;
  final DateTime? approvedAt;

  // Denormalised for display
  final String? studentName;
  final String? roomNumber;

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  int get durationDays => toDate.difference(fromDate).inDays + 1;

  // ─── Firestore Serialisation ─────────────────────────────

  factory LeaveRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LeaveRequestModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      fromDate:
          (data['fromDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      toDate: (data['toDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reason: data['reason'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      wardenRemarks: data['wardenRemarks'] as String?,
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      studentName: data['studentName'] as String?,
      roomNumber: data['roomNumber'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'studentId': studentId,
        'fromDate': Timestamp.fromDate(fromDate),
        'toDate': Timestamp.fromDate(toDate),
        'reason': reason,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
        'wardenRemarks': wardenRemarks,
        'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
        'studentName': studentName,
        'roomNumber': roomNumber,
      };

  LeaveRequestModel copyWith({
    String? id,
    String? studentId,
    DateTime? fromDate,
    DateTime? toDate,
    String? reason,
    String? status,
    DateTime? createdAt,
    String? wardenRemarks,
    DateTime? approvedAt,
    String? studentName,
    String? roomNumber,
  }) =>
      LeaveRequestModel(
        id: id ?? this.id,
        studentId: studentId ?? this.studentId,
        fromDate: fromDate ?? this.fromDate,
        toDate: toDate ?? this.toDate,
        reason: reason ?? this.reason,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        wardenRemarks: wardenRemarks ?? this.wardenRemarks,
        approvedAt: approvedAt ?? this.approvedAt,
        studentName: studentName ?? this.studentName,
        roomNumber: roomNumber ?? this.roomNumber,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeaveRequestModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
