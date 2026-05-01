import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import 'providers/warden_dashboard_provider.dart';

class WardenReportsScreen extends ConsumerWidget {
  const WardenReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(wardenStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.reports, style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (stats) {
          final total = stats['total'] ?? 0;
          final vacant = stats['vacant'] ?? 0;
          final occupied = stats['occupied'] ?? 0;
          final maintenance = stats['maintenance'] ?? 0;
          final totalStudents = stats['totalStudents'] ?? 0;
          final pendingComplaints = stats['pendingComplaints'] ?? 0;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(wardenStatsProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Room Distribution Pie Chart
                _Card(
                  title: 'Room Occupancy',
                  child: SizedBox(
                    height: 200,
                    child: total == 0
                        ? Center(child: Text('No rooms yet', style: AppTextStyles.bodyMedium()))
                        : PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                              sections: [
                                PieChartSectionData(
                                  value: vacant.toDouble(),
                                  title: '$vacant',
                                  color: AppColors.roomVacant,
                                  radius: 50,
                                  titleStyle: AppTextStyles.badge(color: AppColors.white),
                                ),
                                PieChartSectionData(
                                  value: occupied.toDouble(),
                                  title: '$occupied',
                                  color: AppColors.roomOccupied,
                                  radius: 50,
                                  titleStyle: AppTextStyles.badge(color: AppColors.white),
                                ),
                                if (maintenance > 0)
                                  PieChartSectionData(
                                    value: maintenance.toDouble(),
                                    title: '$maintenance',
                                    color: AppColors.roomMaintenance,
                                    radius: 50,
                                    titleStyle: AppTextStyles.badge(color: AppColors.white),
                                  ),
                              ],
                            ),
                          ),
                  ),
                ),
                // Legend
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Legend(color: AppColors.roomVacant, label: 'Vacant'),
                      const SizedBox(width: 16),
                      _Legend(color: AppColors.roomOccupied, label: 'Occupied'),
                      const SizedBox(width: 16),
                      _Legend(color: AppColors.roomMaintenance, label: 'Maintenance'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Stats overview
                _Card(
                  title: 'Overview',
                  child: Column(
                    children: [
                      _StatRow(label: AppStrings.totalRooms, value: '$total', icon: Icons.meeting_room),
                      _StatRow(label: AppStrings.totalStudents, value: '$totalStudents', icon: Icons.people),
                      _StatRow(label: 'Pending Complaints', value: '$pendingComplaints', icon: Icons.warning_amber,
                          color: pendingComplaints > 0 ? AppColors.warning : null),
                      _StatRow(label: 'Occupancy Rate',
                          value: total > 0 ? '${((occupied / total) * 100).toStringAsFixed(1)}%' : 'N/A',
                          icon: Icons.bar_chart),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTextStyles.h4()),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: AppTextStyles.caption()),
    ]);
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value, required this.icon, this.color});
  final String label; final String value; final IconData icon; final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, size: 20, color: color ?? AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppTextStyles.bodyMedium())),
        Text(value, style: AppTextStyles.labelLarge(color: color)),
      ]),
    );
  }
}
