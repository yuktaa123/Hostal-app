import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/warden_dashboard_provider.dart';

class WardenDashboardScreen extends ConsumerWidget {
  const WardenDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(wardenStatsProvider);
    final userName = userAsync.valueOrNull?.name ?? 'Warden';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(wardenStatsProvider),
        child: CustomScrollView(
          slivers: [
            // AppBar
            SliverAppBar(
              expandedHeight: 140,
              floating: true,
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.only(left: 20, bottom: 16, right: 20),
                title: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome,',
                        style: AppTextStyles.bodySmall(color: Colors.white70)),
                    Text(userName,
                        style: AppTextStyles.h3(color: AppColors.white)),
                  ],
                ),
                background: Container(
                  decoration:
                      const BoxDecoration(gradient: AppColors.primaryGradient),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () => context.go(AppRoutes.wardenProfile),
                ),
              ],
            ),

            // Stats grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: statsAsync.when(
                  loading: () => GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: List.generate(
                        4, (_) => const ShimmerStatCard()),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (stats) => GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _StatCard(
                        icon: Icons.people,
                        label: AppStrings.totalStudents,
                        value: '${stats['totalStudents'] ?? 0}',
                        color: AppColors.primary,
                      ),
                      _StatCard(
                        icon: Icons.meeting_room,
                        label: AppStrings.totalRooms,
                        value: '${stats['total'] ?? 0}',
                        color: AppColors.secondary,
                      ),
                      _StatCard(
                        icon: Icons.check_circle,
                        label: AppStrings.vacantRooms,
                        value: '${stats['vacant'] ?? 0}',
                        color: AppColors.success,
                      ),
                      _StatCard(
                        icon: Icons.warning_amber,
                        label: 'Pending Issues',
                        value: '${stats['pendingComplaints'] ?? 0}',
                        color: AppColors.warning,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.quickActions, style: AppTextStyles.h3()),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        QuickActionButton(
                          icon: Icons.people_outline,
                          label: 'Students',
                          onTap: () => context.go(AppRoutes.wardenStudents),
                        ),
                        QuickActionButton(
                          icon: Icons.meeting_room_outlined,
                          label: 'Rooms',
                          onTap: () => context.go(AppRoutes.wardenRooms),
                        ),
                        QuickActionButton(
                          icon: Icons.report_problem_outlined,
                          label: 'Complaints',
                          onTap: () => context.go(AppRoutes.wardenComplaints),
                          color: AppColors.warning,
                          backgroundColor: AppColors.warningContainer,
                        ),
                        QuickActionButton(
                          icon: Icons.event_note_outlined,
                          label: 'Leave',
                          onTap: () => context.go(AppRoutes.wardenLeave),
                        ),
                        QuickActionButton(
                          icon: Icons.campaign_outlined,
                          label: 'Notices',
                          onTap: () => context.go(AppRoutes.wardenNotices),
                        ),
                        QuickActionButton(
                          icon: Icons.payment_outlined,
                          label: 'Fees',
                          onTap: () => context.go(AppRoutes.wardenFees),
                        ),
                        QuickActionButton(
                          icon: Icons.restaurant_menu,
                          label: 'Mess',
                          onTap: () => context.go(AppRoutes.wardenMess),
                        ),
                        QuickActionButton(
                          icon: Icons.bar_chart,
                          label: 'Reports',
                          onTap: () => context.go(AppRoutes.wardenReports),
                          color: AppColors.success,
                          backgroundColor: AppColors.successContainer,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Logout
                    AppOutlinedButton(
                      label: AppStrings.logout,
                      icon: Icons.logout,
                      color: AppColors.error,
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Logout'),
                            content:
                                const Text('Are you sure you want to logout?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text(AppStrings.cancel),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(AppStrings.logout,
                                    style: TextStyle(color: AppColors.error)),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await ref
                              .read(authNotifierProvider.notifier)
                              .signOut();
                        }
                      },
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.statValue(color: color)),
          Text(label, style: AppTextStyles.caption()),
        ],
      ),
    );
  }
}
