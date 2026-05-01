import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a user in the `users/{uid}` Firestore collection.
/// Covers both student and warden roles.
class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.registrationStatus,
    required this.createdAt,
    this.profilePicUrl,
    this.roomId,
    this.emergencyContact,
    this.idProofUrl,
    this.roomPreference,
    this.fcmToken,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;

  /// 'student' | 'warden' | 'superadmin'
  final String role;

  /// 'pending' | 'approved' | 'rejected'
  final String registrationStatus;

  final DateTime createdAt;
  final String? profilePicUrl;

  /// The room currently assigned to this student.
  final String? roomId;

  final EmergencyContact? emergencyContact;
  final String? idProofUrl;
  final String? roomPreference;
  final String? fcmToken;

  bool get isStudent => role == 'student';
  bool get isWarden => role == 'warden';
  bool get isSuperAdmin => role == 'superadmin';
  bool get isApproved => registrationStatus == 'approved';
  bool get isPending => registrationStatus == 'pending';

  // ─── Firestore Serialisation ─────────────────────────────

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      role: data['role'] as String? ?? 'student',
      registrationStatus:
          data['registrationStatus'] as String? ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      profilePicUrl: data['profilePicUrl'] as String?,
      roomId: data['roomId'] as String?,
      emergencyContact: data['emergencyContact'] != null
          ? EmergencyContact.fromMap(
              data['emergencyContact'] as Map<String, dynamic>)
          : null,
      idProofUrl: data['idProofUrl'] as String?,
      roomPreference: data['roomPreference'] as String?,
      fcmToken: data['fcmToken'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'registrationStatus': registrationStatus,
        'createdAt': Timestamp.fromDate(createdAt),
        'profilePicUrl': profilePicUrl,
        'roomId': roomId,
        'emergencyContact': emergencyContact?.toMap(),
        'idProofUrl': idProofUrl,
        'roomPreference': roomPreference,
        'fcmToken': fcmToken,
      };

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? registrationStatus,
    DateTime? createdAt,
    String? profilePicUrl,
    String? roomId,
    EmergencyContact? emergencyContact,
    String? idProofUrl,
    String? roomPreference,
    String? fcmToken,
  }) =>
      UserModel(
        uid: uid ?? this.uid,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        registrationStatus: registrationStatus ?? this.registrationStatus,
        createdAt: createdAt ?? this.createdAt,
        profilePicUrl: profilePicUrl ?? this.profilePicUrl,
        roomId: roomId ?? this.roomId,
        emergencyContact: emergencyContact ?? this.emergencyContact,
        idProofUrl: idProofUrl ?? this.idProofUrl,
        roomPreference: roomPreference ?? this.roomPreference,
        fcmToken: fcmToken ?? this.fcmToken,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          uid == other.uid;

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() => 'UserModel(uid: $uid, name: $name, role: $role)';
}

/// Embedded emergency contact inside a user document.
class EmergencyContact {
  const EmergencyContact({
    required this.name,
    required this.phone,
    required this.relation,
  });

  final String name;
  final String phone;
  final String relation;

  factory EmergencyContact.fromMap(Map<String, dynamic> map) =>
      EmergencyContact(
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        relation: map['relation'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'relation': relation,
      };
}
