import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a complaint in the `complaints/{complaintId}` collection.
class ComplaintModel {
  const ComplaintModel({
    required this.id,
    required this.studentId,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.photoUrl,
    this.assignedTo,
    this.resolutionNote,
    this.studentName,
    this.roomNumber,
  });

  final String id;
  final String studentId;

  /// 'Electrical' | 'Plumbing' | 'Cleanliness' | 'Other'
  final String category;

  final String description;
  final String? photoUrl;

  /// 'Pending' | 'In Progress' | 'Resolved'
  final String status;

  /// UID of the warden/staff member assigned to this complaint.
  final String? assignedTo;
  final String? resolutionNote;

  final DateTime createdAt;
  final DateTime updatedAt;

  // Denormalised for display
  final String? studentName;
  final String? roomNumber;

  bool get isPending => status == 'Pending';
  bool get isInProgress => status == 'In Progress';
  bool get isResolved => status == 'Resolved';

  // ─── Firestore Serialisation ─────────────────────────────

  factory ComplaintModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ComplaintModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      category: data['category'] as String? ?? 'Other',
      description: data['description'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      status: data['status'] as String? ?? 'Pending',
      assignedTo: data['assignedTo'] as String?,
      resolutionNote: data['resolutionNote'] as String?,
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt:
          (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      studentName: data['studentName'] as String?,
      roomNumber: data['roomNumber'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'studentId': studentId,
        'category': category,
        'description': description,
        'photoUrl': photoUrl,
        'status': status,
        'assignedTo': assignedTo,
        'resolutionNote': resolutionNote,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'studentName': studentName,
        'roomNumber': roomNumber,
      };

  ComplaintModel copyWith({
    String? id,
    String? studentId,
    String? category,
    String? description,
    String? photoUrl,
    String? status,
    String? assignedTo,
    String? resolutionNote,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? studentName,
    String? roomNumber,
  }) =>
      ComplaintModel(
        id: id ?? this.id,
        studentId: studentId ?? this.studentId,
        category: category ?? this.category,
        description: description ?? this.description,
        photoUrl: photoUrl ?? this.photoUrl,
        status: status ?? this.status,
        assignedTo: assignedTo ?? this.assignedTo,
        resolutionNote: resolutionNote ?? this.resolutionNote,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        studentName: studentName ?? this.studentName,
        roomNumber: roomNumber ?? this.roomNumber,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComplaintModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
