import '../../../models/fee_model.dart';
import '../../../models/notice_model.dart';
import '../../../models/user_model.dart';

/// Aggregated data bundle for the Student Dashboard.
/// Combines user profile, latest fee, pending complaint count, and recent notices.
class DashboardData {
  const DashboardData({
    required this.user,
    required this.latestFee,
    required this.pendingComplaintsCount,
    required this.latestNotices,
    required this.totalNoticesCount,
  });

  final UserModel? user;
  final FeeModel? latestFee;
  final int pendingComplaintsCount;
  final List<NoticeModel> latestNotices;
  final int totalNoticesCount;
}
