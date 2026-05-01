import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a room in the `rooms/{roomId}` Firestore collection.
class RoomModel {
  const RoomModel({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.type,
    required this.capacity,
    required this.pricePerMonth,
    required this.status,
    required this.amenities,
    required this.currentOccupants,
    this.photos = const [],
    this.description,
  });

  final String id;
  final String roomNumber;
  final int floor;

  /// 'single' | 'double' | 'triple'
  final String type;

  final int capacity;
  final double pricePerMonth;

  /// 'vacant' | 'occupied' | 'maintenance'
  final String status;

  final List<String> amenities;

  /// List of student UIDs currently in this room.
  final List<String> currentOccupants;

  final List<String> photos;
  final String? description;

  int get availableSlots => capacity - currentOccupants.length;
  bool get isVacant => status == 'vacant';
  bool get isOccupied => status == 'occupied';
  bool get isUnderMaintenance => status == 'maintenance';
  bool get hasAC => amenities.contains('AC');

  // ─── Firestore Serialisation ─────────────────────────────

  factory RoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RoomModel(
      id: doc.id,
      roomNumber: data['roomNumber'] as String? ?? '',
      floor: (data['floor'] as num?)?.toInt() ?? 0,
      type: data['type'] as String? ?? 'single',
      capacity: (data['capacity'] as num?)?.toInt() ?? 1,
      pricePerMonth: (data['pricePerMonth'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? 'vacant',
      amenities: List<String>.from(data['amenities'] as List? ?? []),
      currentOccupants:
          List<String>.from(data['currentOccupants'] as List? ?? []),
      photos: List<String>.from(data['photos'] as List? ?? []),
      description: data['description'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'roomNumber': roomNumber,
        'floor': floor,
        'type': type,
        'capacity': capacity,
        'pricePerMonth': pricePerMonth,
        'status': status,
        'amenities': amenities,
        'currentOccupants': currentOccupants,
        'photos': photos,
        'description': description,
      };

  RoomModel copyWith({
    String? id,
    String? roomNumber,
    int? floor,
    String? type,
    int? capacity,
    double? pricePerMonth,
    String? status,
    List<String>? amenities,
    List<String>? currentOccupants,
    List<String>? photos,
    String? description,
  }) =>
      RoomModel(
        id: id ?? this.id,
        roomNumber: roomNumber ?? this.roomNumber,
        floor: floor ?? this.floor,
        type: type ?? this.type,
        capacity: capacity ?? this.capacity,
        pricePerMonth: pricePerMonth ?? this.pricePerMonth,
        status: status ?? this.status,
        amenities: amenities ?? this.amenities,
        currentOccupants: currentOccupants ?? this.currentOccupants,
        photos: photos ?? this.photos,
        description: description ?? this.description,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'RoomModel(id: $id, number: $roomNumber, floor: $floor, status: $status)';
}
