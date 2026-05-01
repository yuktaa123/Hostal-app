import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a notice in the `notices/{noticeId}` Firestore collection.
class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.postedBy,
    required this.createdAt,
    required this.isUrgent,
    this.imageUrl,
    this.postedByName,
  });

  final String id;
  final String title;
  final String description;

  /// 'General' | 'Urgent' | 'Events'
  final String category;

  final String postedBy; // Warden UID
  final String? postedByName;
  final DateTime createdAt;
  final bool isUrgent;
  final String? imageUrl;

  // ─── Firestore Serialisation ─────────────────────────────

  factory NoticeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NoticeModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'General',
      postedBy: data['postedBy'] as String? ?? '',
      postedByName: data['postedByName'] as String?,
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isUrgent: data['isUrgent'] as bool? ?? false,
      imageUrl: data['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'description': description,
        'category': category,
        'postedBy': postedBy,
        'postedByName': postedByName,
        'createdAt': Timestamp.fromDate(createdAt),
        'isUrgent': isUrgent,
        'imageUrl': imageUrl,
      };

  NoticeModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? postedBy,
    String? postedByName,
    DateTime? createdAt,
    bool? isUrgent,
    String? imageUrl,
  }) =>
      NoticeModel(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        postedBy: postedBy ?? this.postedBy,
        postedByName: postedByName ?? this.postedByName,
        createdAt: createdAt ?? this.createdAt,
        isUrgent: isUrgent ?? this.isUrgent,
        imageUrl: imageUrl ?? this.imageUrl,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoticeModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
