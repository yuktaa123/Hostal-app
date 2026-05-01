import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/fee_model.dart';
import '../../../models/notice_model.dart';
import '../../../models/user_model.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import '../domain/dashboard_data.dart';
import 'providers/dashboard_provider.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: dashboardAsync.when(
        loading: () => const _DashboardShimmer(),
        error: (error, _) => SafeArea(
          child: ErrorStateWidget(
            message: error.toString(),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
        ),
        data: (data) => _DashboardContent(data: data),
      ),
    );
  }
}

// ─── Main Content ─────────────────────────────────────────────────────────────

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(dashboardProvider);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ─── App Bar ───────────────────────────────────────
          _DashboardAppBar(user: data.user),

          // ─── Welcome Card ──────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _WelcomeCard(user: data.user),
            ),
          ),

          // ─── Stats Grid ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _StatsGrid(data: data),
            ),
          ),

          // ─── Quick Actions ─────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: _QuickActionsSection(),
            ),
          ),

          // ─── Recent Notices ────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: _NoticesPreview(
                notices: data.latestNotices,
                totalCount: data.totalNoticesCount,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ─── App Bar ──────────────────────────────────────────────────────────────────

class _DashboardAppBar extends StatelessWidget {
  const _DashboardAppBar({required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final initial =
        (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'S';

    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Text(
            'HostelEase',
            style: AppTextStyles.h3(color: AppColors.primary),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          color: AppColors.textPrimary,
          tooltip: 'Notifications',
          onPressed: () {},
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.studentProfile),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Text(
                initial,
                style: AppTextStyles.labelLarge(color: AppColors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Welcome Card ─────────────────────────────────────────────────────────────

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.user});

  final UserModel? user;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final name = user?.name ?? 'Student';
    final hasRoom = user?.roomId != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()},',
                  style: AppTextStyles.bodyMedium(
                      color: AppColors.white.withOpacity(0.85)),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  style: AppTextStyles.h2(color: AppColors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      hasRoom
                          ? Icons.home_rounded
                          : Icons.home_outlined,
                      size: 16,
                      color: AppColors.white.withOpacity(0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasRoom ? 'Room Assigned' : 'No Room Assigned',
                      style: AppTextStyles.labelMedium(
                          color: AppColors.white.withOpacity(0.9)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.apartment_rounded,
              size: 34,
              color: AppColors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Grid ───────────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final fee = data.latestFee;

    final feeLabel = fee == null
        ? 'No Record'
        : fee.isPaid
            ? 'Paid'
            : fee.isOverdue
                ? 'Overdue'
                : '₹${fee.dueAmount.toStringAsFixed(0)} Due';

    final feeColor = fee == null
        ? AppColors.textSecondary
        : fee.isPaid
            ? AppColors.success
            : fee.isOverdue
                ? AppColors.error
                : AppColors.warning;

    final feeIcon = fee == null
        ? Icons.receipt_long_outlined
        : fee.isPaid
            ? Icons.check_circle_outline_rounded
            : fee.isOverdue
                ? Icons.warning_amber_rounded
                : Icons.pending_actions_rounded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Overview', style: AppTextStyles.h4()),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: feeIcon,
                iconColor: feeColor,
                label: 'Fee Status',
                value: feeLabel,
                valueColor: feeColor,
                subtitle: fee != null && !fee.isPaid
                    ? 'Due ${DateFormat('dd MMM').format(fee.dueDate)}'
                    : fee != null
                        ? DateFormat('MMM yyyy').format(fee.dueDate)
                        : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: data.pendingComplaintsCount == 0
                    ? Icons.task_alt_rounded
                    : Icons.report_problem_outlined,
                iconColor: data.pendingComplaintsCount == 0
                    ? AppColors.success
                    : AppColors.warning,
                label: 'Complaints',
                value: data.pendingComplaintsCount == 0
                    ? 'All Clear'
                    : '${data.pendingComplaintsCount} Pending',
                valueColor: data.pendingComplaintsCount == 0
                    ? AppColors.success
                    : AppColors.warning,
                subtitle: 'Pending issues',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.campaign_outlined,
                iconColor: AppColors.primary,
                label: 'Notices',
                value: '${data.totalNoticesCount}',
                valueColor: AppColors.primary,
                subtitle: 'Total notices',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.meeting_room_outlined,
                iconColor: AppColors.secondary,
                label: 'My Room',
                value: data.user?.roomId != null ? 'Assigned' : 'Not Assigned',
                valueColor: data.user?.roomId != null
                    ? AppColors.success
                    : AppColors.textSecondary,
                subtitle: data.user?.roomId != null ? 'View details' : 'Pending',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
    this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppTextStyles.h4(color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.labelSmall()),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: AppTextStyles.caption(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Quick Actions ────────────────────────────────────────────────────────────

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTextStyles.h4()),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.payment_rounded,
                label: 'Pay Fee',
                color: AppColors.success,
                onTap: () => context.push(AppRoutes.studentFees),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.build_circle_outlined,
                label: 'Raise Issue',
                color: AppColors.warning,
                onTap: () => context.push(AppRoutes.studentNewComplaint),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.campaign_rounded,
                label: 'Notices',
                color: AppColors.primary,
                onTap: () => context.push(AppRoutes.studentNotices),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.flight_takeoff_rounded,
                label: 'Request Leave',
                color: AppColors.secondary,
                onTap: () => context.push(AppRoutes.studentNewLeave),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: AppTextStyles.labelMedium(color: AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Notices Preview ──────────────────────────────────────────────────────────

class _NoticesPreview extends StatelessWidget {
  const _NoticesPreview({
    required this.notices,
    required this.totalCount,
  });

  final List<NoticeModel> notices;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Notices', style: AppTextStyles.h4()),
            TextButton(
              onPressed: () => context.push(AppRoutes.studentNotices),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              child: Text(
                'See all ($totalCount)',
                style: AppTextStyles.labelMedium(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (notices.isEmpty)
          EmptyStateWidget(
            title: 'No Notices Yet',
            subtitle: 'Check back later for hostel updates.',
            icon: Icons.campaign_outlined,
            iconSize: 48,
          )
        else
          ...notices.map((notice) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _NoticeCard(notice: notice),
              )),
      ],
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});

  final NoticeModel notice;

  Color get _categoryColor {
    switch (notice.category) {
      case 'Urgent':
        return AppColors.error;
      case 'Events':
        return AppColors.secondary;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppColors.cardShadow,
        border: notice.isUrgent
            ? Border.all(color: AppColors.error.withOpacity(0.4), width: 1.5)
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _categoryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              notice.isUrgent
                  ? Icons.priority_high_rounded
                  : Icons.campaign_outlined,
              size: 22,
              color: _categoryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notice.title,
                        style: AppTextStyles.labelLarge(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (notice.isUrgent) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'URGENT',
                          style: AppTextStyles.badge(color: AppColors.error),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notice.description,
                  style: AppTextStyles.bodySmall(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _categoryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        notice.category,
                        style: AppTextStyles.caption(color: _categoryColor),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('dd MMM').format(notice.createdAt),
                      style: AppTextStyles.caption(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shimmer Loading ──────────────────────────────────────────────────────────

class _DashboardShimmer extends StatelessWidget {
  const _DashboardShimmer();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App bar shimmer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const ShimmerBox(width: 120, height: 24),
                Row(
                  children: [
                    const ShimmerBox(width: 36, height: 36, borderRadius: 18),
                    const SizedBox(width: 8),
                    const ShimmerBox(width: 36, height: 36, borderRadius: 18),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Welcome card shimmer
            const ShimmerBox(height: 110, borderRadius: 20),
            const SizedBox(height: 20),
            // Section title
            const ShimmerBox(width: 80, height: 18),
            const SizedBox(height: 12),
            // Stats grid shimmer
            Row(
              children: const [
                Expanded(child: ShimmerStatCard()),
                SizedBox(width: 12),
                Expanded(child: ShimmerStatCard()),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(child: ShimmerStatCard()),
                SizedBox(width: 12),
                Expanded(child: ShimmerStatCard()),
              ],
            ),
            const SizedBox(height: 20),
            // Quick actions title
            const ShimmerBox(width: 110, height: 18),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(child: ShimmerBox(height: 90, borderRadius: 16)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 90, borderRadius: 16)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(child: ShimmerBox(height: 90, borderRadius: 16)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 90, borderRadius: 16)),
              ],
            ),
            const SizedBox(height: 20),
            // Notices title
            const ShimmerBox(width: 130, height: 18),
            const SizedBox(height: 12),
            const ShimmerListTile(),
            const ShimmerListTile(),
            const ShimmerListTile(),
          ],
        ),
      ),
    );
  }
}
