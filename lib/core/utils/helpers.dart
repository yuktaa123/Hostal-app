import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Stateless utility helpers used throughout the app.
class AppHelpers {
  AppHelpers._();

  // ─── Date & Time ─────────────────────────────────────────

  /// e.g. "15 Jan 2025"
  static String formatDate(DateTime date) =>
      DateFormat('dd MMM yyyy').format(date);

  /// e.g. "15 Jan 2025, 10:30 AM"
  static String formatDateTime(DateTime date) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(date);

  /// e.g. "Jan 2025"
  static String formatMonthYear(DateTime date) =>
      DateFormat('MMM yyyy').format(date);

  /// e.g. "10:30 AM"
  static String formatTime(DateTime date) =>
      DateFormat('hh:mm a').format(date);

  /// Human-readable relative time: "2 hours ago", "Yesterday", etc.
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatDate(date);
  }

  /// Days remaining until a future date.
  static int daysUntil(DateTime date) =>
      date.difference(DateTime.now()).inDays;

  // ─── Currency ────────────────────────────────────────────

  /// e.g. "₹1,500.00"
  static String formatCurrency(double amount) =>
      NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(amount);

  /// e.g. "₹1,500"
  static String formatCurrencyCompact(double amount) =>
      '₹${NumberFormat('#,##,###').format(amount.round())}';

  // ─── String Helpers ───────────────────────────────────────

  /// "john doe" → "John Doe"
  static String toTitleCase(String text) => text
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');

  /// First + last initial avatar text: "Yukta Sharma" → "YS"
  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Truncate with ellipsis: "This is a long te..."
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // ─── Status Helpers ───────────────────────────────────────

  /// Color for complaint/booking/leave status badges.
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'in progress':
      case 'confirmed':
      case 'approved':
        return AppColors.info;
      case 'resolved':
      case 'paid':
      case 'checked_in':
        return AppColors.success;
      case 'rejected':
      case 'cancelled':
      case 'unpaid':
        return AppColors.error;
      case 'partial':
        return AppColors.warningLight;
      default:
        return AppColors.textTertiary;
    }
  }

  /// Background container color for status chips.
  static Color statusContainerColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warningContainer;
      case 'in progress':
      case 'confirmed':
      case 'approved':
        return AppColors.infoContainer;
      case 'resolved':
      case 'paid':
      case 'checked_in':
        return AppColors.successContainer;
      case 'rejected':
      case 'cancelled':
      case 'unpaid':
        return AppColors.errorContainer;
      case 'partial':
        return AppColors.warningContainer;
      default:
        return AppColors.surfaceVariant;
    }
  }

  /// Color for room status dot.
  static Color roomStatusColor(String status) {
    switch (status) {
      case AppConstants.roomStatusVacant:
        return AppColors.roomVacant;
      case AppConstants.roomStatusOccupied:
        return AppColors.roomOccupied;
      case AppConstants.roomStatusMaintenance:
        return AppColors.roomMaintenance;
      default:
        return AppColors.textTertiary;
    }
  }

  // ─── Floor Label ─────────────────────────────────────────

  /// 1 → "1st Floor", 2 → "2nd Floor", etc.
  static String floorLabel(int floor) {
    if (floor == 0) return 'Ground Floor';
    final suffix = (floor == 1)
        ? 'st'
        : (floor == 2)
            ? 'nd'
            : (floor == 3)
                ? 'rd'
                : 'th';
    return '$floor$suffix Floor';
  }

  // ─── Snackbar Helpers ────────────────────────────────────

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: AppColors.info,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // ─── Dismiss Keyboard ────────────────────────────────────

  static void dismissKeyboard(BuildContext context) =>
      FocusScope.of(context).unfocus();
}
