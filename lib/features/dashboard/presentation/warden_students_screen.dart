import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';

/// Streams all students.
final allStudentsProvider = StreamProvider.autoDispose<List<UserModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchAllStudents();
});

class WardenStudentsScreen extends ConsumerStatefulWidget {
  const WardenStudentsScreen({super.key});

  @override
  ConsumerState<WardenStudentsScreen> createState() =>
      _WardenStudentsScreenState();
}

class _WardenStudentsScreenState extends ConsumerState<WardenStudentsScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(allStudentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.studentManagement,
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: _statusFilter == null,
                  onTap: () => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Pending',
                  isSelected: _statusFilter == AppConstants.statusPending,
                  onTap: () => setState(
                      () => _statusFilter = AppConstants.statusPending),
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Approved',
                  isSelected: _statusFilter == AppConstants.statusApproved,
                  onTap: () => setState(
                      () => _statusFilter = AppConstants.statusApproved),
                  color: AppColors.success,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Rejected',
                  isSelected: _statusFilter == AppConstants.statusRejected,
                  onTap: () => setState(
                      () => _statusFilter = AppConstants.statusRejected),
                  color: AppColors.error,
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(allStudentsProvider),
              child: studentsAsync.when(
                loading: () => const ShimmerListView(),
                error: (e, _) => ErrorStateWidget(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(allStudentsProvider),
                ),
                data: (students) {
                  final filtered = _statusFilter == null
                      ? students
                      : students
                          .where(
                              (s) => s.registrationStatus == _statusFilter)
                          .toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 100),
                        EmptyStateWidget(
                          title: AppStrings.emptyStudents,
                          icon: Icons.people_outline,
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) =>
                        _StudentCard(student: filtered[i]),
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

class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.student});
  final UserModel student;

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (student.registrationStatus) {
      case 'approved':
        statusColor = AppColors.success;
        break;
      case 'rejected':
        statusColor = AppColors.error;
        break;
      default:
        statusColor = AppColors.warning;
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
          backgroundImage: student.profilePicUrl != null
              ? NetworkImage(student.profilePicUrl!)
              : null,
          child: student.profilePicUrl == null
              ? Text(
                  student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                  style: AppTextStyles.labelLarge(color: AppColors.primary),
                )
              : null,
        ),
        title: Text(student.name, style: AppTextStyles.labelLarge()),
        subtitle: Text(student.email, style: AppTextStyles.bodySmall()),
        trailing: StatusBadge(
          label: student.registrationStatus.toUpperCase(),
          color: statusColor,
          backgroundColor: statusColor.withOpacity(0.15),
        ),
        onTap: () => context.go(
          '${AppRoutes.wardenStudents}/${student.uid}',
          extra: student,
        ),
      ),
    );
  }
}
