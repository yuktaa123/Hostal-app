import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/complaint_model.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/complaints_provider.dart';

class ComplaintsScreen extends ConsumerWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complaintsAsync = ref.watch(studentComplaintsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.complaints, style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(AppRoutes.studentNewComplaint),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Raise Issue'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(studentComplaintsProvider),
        child: complaintsAsync.when(
          loading: () => const ShimmerListView(),
          error: (e, _) => ErrorStateWidget(
            message: e.toString(),
            onRetry: () => ref.invalidate(studentComplaintsProvider),
          ),
          data: (complaints) {
            if (complaints.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  EmptyStateWidget(
                    title: AppStrings.emptyComplaints,
                    subtitle: 'Tap the button below to raise a new complaint.',
                    icon: Icons.check_circle_outline,
                  ),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: complaints.length,
              itemBuilder: (_, i) => _ComplaintCard(complaint: complaints[i]),
            );
          },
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
    Color statusBgColor;

    switch (complaint.status) {
      case 'Resolved':
        statusColor = AppColors.success;
        statusBgColor = AppColors.successContainer;
        break;
      case 'In Progress':
        statusColor = AppColors.warning;
        statusBgColor = AppColors.warningContainer;
        break;
      default:
        statusColor = AppColors.error;
        statusBgColor = AppColors.errorContainer;
    }

    IconData categoryIcon;
    switch (complaint.category) {
      case 'Electrical':
        categoryIcon = Icons.electrical_services;
        break;
      case 'Plumbing':
        categoryIcon = Icons.plumbing;
        break;
      case 'Cleanliness':
        categoryIcon = Icons.cleaning_services;
        break;
      default:
        categoryIcon = Icons.report_problem_outlined;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppColors.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(
          '${AppRoutes.studentComplaints}/${complaint.id}',
          extra: complaint,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(categoryIcon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(complaint.category, style: AppTextStyles.labelLarge()),
                    const SizedBox(height: 4),
                    Text(
                      complaint.description,
                      style: AppTextStyles.bodySmall(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(dateStr, style: AppTextStyles.caption()),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: complaint.status,
                color: statusColor,
                backgroundColor: statusBgColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
