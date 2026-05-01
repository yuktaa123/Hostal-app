import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ─── String Extensions ────────────────────────────────────────────────────────

extension StringX on String {
  String get titleCase {
    if (isEmpty) return this;
    return split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  bool get isValidEmail {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(this);
  }

  bool get isValidPhone {
    return RegExp(r'^(?:\+91|0)?[6-9]\d{9}$')
        .hasMatch(replaceAll(RegExp(r'[\s\-\(\)]'), ''));
  }

  /// "John Doe" → "JD"
  String get initials {
    final parts = trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

// ─── DateTime Extensions ─────────────────────────────────────────────────────

extension DateTimeX on DateTime {
  String get formattedDate => DateFormat('dd MMM yyyy').format(this);
  String get formattedDateTime => DateFormat('dd MMM yyyy, hh:mm a').format(this);
  String get formattedMonthYear => DateFormat('MMM yyyy').format(this);
  String get formattedTime => DateFormat('hh:mm a').format(this);
  String get formattedDay => DateFormat('EEEE').format(this); // "Monday"
  String get formattedShortDay => DateFormat('EEE').format(this); // "Mon"

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  bool get isPast => isBefore(DateTime.now());
  bool get isFuture => isAfter(DateTime.now());

  int get daysUntil => difference(DateTime.now()).inDays;

  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formattedDate;
  }

  /// Start of this day: 2025-01-15 00:00:00
  DateTime get startOfDay => DateTime(year, month, day);

  /// End of this day: 2025-01-15 23:59:59
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);
}

// ─── double Extensions ────────────────────────────────────────────────────────

extension DoubleX on double {
  String get inr => '₹${NumberFormat('#,##,###').format(round())}';
  String get inrDecimal =>
      NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(this);
}

extension IntX on int {
  String get inr => '₹${NumberFormat('#,##,###').format(this)}';

  String get floorLabel {
    if (this == 0) return 'Ground Floor';
    final suffix = this == 1
        ? 'st'
        : this == 2
            ? 'nd'
            : this == 3
                ? 'rd'
                : 'th';
    return '$this$suffix Floor';
  }
}

// ─── BuildContext Extensions ──────────────────────────────────────────────────

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  void pop<T>([T? result]) => Navigator.of(this).pop(result);
  bool get canPop => Navigator.of(this).canPop();
}

// ─── Widget Extensions ────────────────────────────────────────────────────────

extension WidgetX on Widget {
  Widget paddingAll(double value) => Padding(
        padding: EdgeInsets.all(value),
        child: this,
      );

  Widget paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
        child: this,
      );

  Widget paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      Padding(
        padding: EdgeInsets.only(
          left: left,
          top: top,
          right: right,
          bottom: bottom,
        ),
        child: this,
      );

  Widget get center => Center(child: this);

  Widget expand({int flex = 1}) => Expanded(flex: flex, child: this);

  Widget visibility(bool visible) =>
      Visibility(visible: visible, child: this);

  Widget onTap(VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: this,
      );
}

// ─── List Extensions ─────────────────────────────────────────────────────────

extension ListX<T> on List<T> {
  /// Returns null if the list is empty.
  T? get firstOrNull => isEmpty ? null : first;

  /// Safe element-at — returns null if index is out of range.
  T? elementAtOrNull(int index) =>
      index >= 0 && index < length ? this[index] : null;
}
