import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents the weekly mess menu in the `messMenu/{weekId}` collection.
class MessMenuModel {
  const MessMenuModel({
    required this.id,
    required this.weekStartDate,
    required this.menu,
  });

  final String id;
  final DateTime weekStartDate;

  /// Map of day name → DayMenu.
  /// Keys: 'monday', 'tuesday', ..., 'sunday'
  final Map<String, DayMenu> menu;

  DayMenu? getDay(String day) => menu[day.toLowerCase()];

  // ─── Firestore Serialisation ─────────────────────────────

  factory MessMenuModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final menuData = data['menu'] as Map<String, dynamic>? ?? {};

    final parsedMenu = <String, DayMenu>{};
    for (final day in menuData.keys) {
      final dayData = menuData[day] as Map<String, dynamic>?;
      if (dayData != null) {
        parsedMenu[day] = DayMenu.fromMap(dayData);
      }
    }

    return MessMenuModel(
      id: doc.id,
      weekStartDate:
          (data['weekStartDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      menu: parsedMenu,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'weekStartDate': Timestamp.fromDate(weekStartDate),
        'menu': menu.map((key, value) => MapEntry(key, value.toMap())),
      };

  MessMenuModel copyWith({
    String? id,
    DateTime? weekStartDate,
    Map<String, DayMenu>? menu,
  }) =>
      MessMenuModel(
        id: id ?? this.id,
        weekStartDate: weekStartDate ?? this.weekStartDate,
        menu: menu ?? this.menu,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessMenuModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// The three meals for a single day.
class DayMenu {
  const DayMenu({
    required this.breakfast,
    required this.lunch,
    required this.dinner,
  });

  final String breakfast;
  final String lunch;
  final String dinner;

  factory DayMenu.fromMap(Map<String, dynamic> map) => DayMenu(
        breakfast: map['breakfast'] as String? ?? 'Not set',
        lunch: map['lunch'] as String? ?? 'Not set',
        dinner: map['dinner'] as String? ?? 'Not set',
      );

  Map<String, dynamic> toMap() => {
        'breakfast': breakfast,
        'lunch': lunch,
        'dinner': dinner,
      };

  DayMenu copyWith({
    String? breakfast,
    String? lunch,
    String? dinner,
  }) =>
      DayMenu(
        breakfast: breakfast ?? this.breakfast,
        lunch: lunch ?? this.lunch,
        dinner: dinner ?? this.dinner,
      );
}

/// Meal rating submitted by a student.
class MealRating {
  const MealRating({
    required this.studentId,
    required this.date,
    required this.mealType,
    required this.rating,
  });

  final String studentId;
  final DateTime date;
  final String mealType; // 'breakfast' | 'lunch' | 'dinner'
  final int rating;      // 1–5 (emoji mapped)

  Map<String, dynamic> toMap() => {
        'studentId': studentId,
        'date': Timestamp.fromDate(date),
        'mealType': mealType,
        'rating': rating,
      };

  factory MealRating.fromMap(Map<String, dynamic> map) => MealRating(
        studentId: map['studentId'] as String? ?? '',
        date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        mealType: map['mealType'] as String? ?? 'lunch',
        rating: (map['rating'] as num?)?.toInt() ?? 3,
      );
}
