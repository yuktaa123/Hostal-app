import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/complaint_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';

/// Streams all complaints for warden.
final allComplaintsProvider =
    StreamProvider.autoDispose<List<ComplaintModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchAllComplaints();
});

class WardenComplaintsScreen extends ConsumerStatefulWidget {
  const WardenComplaintsScreen({super.key});

  @override
  ConsumerState<WardenComplaintsScreen> createState() =>
      _WardenComplaintsScreenState();
}

class _WardenComplaintsScreenState
    extends ConsumerState<WardenComplaintsScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final complaintsAsync = ref.watch(allComplaintsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('All Complaints',
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _FilterChip(
                    label: 'All',
                    isSelected: _statusFilter == null,
                    onTap: () => setState(() => _statusFilter = null)),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'Pending',
                    isSelected:
                        _statusFilter == AppConstants.complaintPending,
                    onTap: () => setState(() =>
                        _statusFilter = AppConstants.complaintPending),
                    color: AppColors.error),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'In Progress',
                    isSelected:
                        _statusFilter == AppConstants.complaintInProgress,
                    onTap: () => setState(() =>
                        _statusFilter = AppConstants.complaintInProgress),
                    color: AppColors.warning),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'Resolved',
                    isSelected:
                        _statusFilter == AppConstants.complaintResolved,
                    onTap: () => setState(() =>
                        _statusFilter = AppConstants.complaintResolved),
                    color: AppColors.success),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(allComplaintsProvider),
              child: complaintsAsync.when(
                loading: () => const ShimmerListView(),
                error: (e, _) => ErrorStateWidget(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(allComplaintsProvider),
                ),
                data: (complaints) {
                  final filtered = _statusFilter == null
                      ? complaints
                      : complaints
                          .where((c) => c.status == _statusFilter)
                          .toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 100),
                        EmptyStateWidget(
                          title: 'No complaints found',
                          icon: Icons.check_circle_outline,
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) =>
                        _ComplaintCard(complaint: filtered[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium(
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard({required this.complaint});
  final ComplaintModel complaint;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy').format(complaint.createdAt);

    Color statusColor;
    switch (complaint.status) {
      case 'Resolved':
        statusColor = AppColors.success;
        break;
      case 'In Progress':
        statusColor = AppColors.warning;
        break;
      default:
        statusColor = AppColors.error;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.surface,
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryContainer,
          child: Icon(
            complaint.category == 'Electrical'
                ? Icons.electrical_services
                : complaint.category == 'Plumbing'
                    ? Icons.plumbing
                    : complaint.category == 'Cleanliness'
                        ? Icons.cleaning_services
                        : Icons.report_problem_outlined,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(complaint.category, style: AppTextStyles.labelLarge()),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(complaint.description,
                style: AppTextStyles.bodySmall(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            if (complaint.studentName != null)
              Text('By: ${complaint.studentName}',
                  style: AppTextStyles.caption()),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusBadge(
              label: complaint.status,
              color: statusColor,
              backgroundColor: statusColor.withOpacity(0.15),
            ),
            const SizedBox(height: 4),
            Text(dateStr, style: AppTextStyles.caption()),
          ],
        ),
        onTap: () => context.go(
          '${AppRoutes.wardenComplaints}/${complaint.id}',
          extra: complaint,
        ),
      ),
    );
  }
}
