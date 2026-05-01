import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/leave_request_model.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/leave_provider.dart';

class LeaveScreen extends ConsumerWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaveAsync = ref.watch(studentLeaveProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.leave, style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(AppRoutes.studentNewLeave),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Apply Leave'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(studentLeaveProvider),
        child: leaveAsync.when(
          loading: () => const ShimmerListView(),
          error: (e, _) => ErrorStateWidget(
            message: e.toString(),
            onRetry: () => ref.invalidate(studentLeaveProvider),
          ),
          data: (requests) {
            if (requests.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  EmptyStateWidget(
                    title: AppStrings.emptyLeave,
                    subtitle: 'Tap the button below to apply for leave.',
                    icon: Icons.event_available,
                  ),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: requests.length,
              itemBuilder: (_, i) => _LeaveCard(request: requests[i]),
            );
          },
        ),
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.request});
  final LeaveRequestModel request;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM');
    final fromStr = dateFormat.format(request.fromDate);
    final toStr = dateFormat.format(request.toDate);

    Color statusColor;
    Color statusBgColor;
    switch (request.status) {
      case 'approved':
        statusColor = AppColors.success;
        statusBgColor = AppColors.successContainer;
        break;
      case 'rejected':
        statusColor = AppColors.error;
        statusBgColor = AppColors.errorContainer;
        break;
      default:
        statusColor = AppColors.warning;
        statusBgColor = AppColors.warningContainer;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.event_note,
                      color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$fromStr - $toStr',
                          style: AppTextStyles.labelLarge()),
                      const SizedBox(height: 2),
                      Text('${request.durationDays} day(s)',
                          style: AppTextStyles.bodySmall()),
                    ],
                  ),
                ),
                StatusBadge(
                  label: request.status.toUpperCase(),
                  color: statusColor,
                  backgroundColor: statusBgColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              request.reason,
              style: AppTextStyles.bodyMedium(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (request.wardenRemarks != null &&
                request.wardenRemarks!.isNotEmpty) ...[
              const Divider(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.comment_outlined,
                      size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Warden: ${request.wardenRemarks}',
                      style: AppTextStyles.bodySmall(),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
