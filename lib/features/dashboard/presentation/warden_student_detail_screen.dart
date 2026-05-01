import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';

class WardenStudentDetailScreen extends ConsumerWidget {
  const WardenStudentDetailScreen({super.key, required this.student});
  final UserModel student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('dd MMM yyyy');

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

    return Scaffold(
      appBar: AppBar(
        title: Text('Student Details',
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      bottomNavigationBar: student.isPending
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppOutlinedButton(
                      label: AppStrings.reject,
                      icon: Icons.close,
                      color: AppColors.error,
                      onPressed: () => _updateStatus(
                          context, ref, AppConstants.statusRejected),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: AppStrings.approve,
                      icon: Icons.check,
                      backgroundColor: AppColors.success,
                      onPressed: () => _updateStatus(
                          context, ref, AppConstants.statusApproved),
                    ),
                  ),
                ],
              ),
            )
          : null,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.white,
                    backgroundImage: student.profilePicUrl != null
                        ? NetworkImage(student.profilePicUrl!)
                        : null,
                    child: student.profilePicUrl == null
                        ? Text(
                            student.name.isNotEmpty
                                ? student.name[0].toUpperCase()
                                : '?',
                            style: AppTextStyles.displayLarge(
                                color: AppColors.primary),
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(student.name,
                      style: AppTextStyles.h1(color: AppColors.white)),
                  const SizedBox(height: 4),
                  Text(student.email,
                      style: AppTextStyles.bodyMedium(color: Colors.white70)),
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: student.registrationStatus.toUpperCase(),
                    color: AppColors.white,
                    backgroundColor: statusColor,
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InfoCard(
                    title: 'Personal Information',
                    children: [
                      _InfoRow(
                          icon: Icons.phone,
                          label: 'Phone',
                          value: student.phone.isEmpty
                              ? 'Not provided'
                              : student.phone),
                      _InfoRow(
                          icon: Icons.meeting_room,
                          label: 'Room',
                          value: student.roomId ?? 'Not assigned'),
                      _InfoRow(
                          icon: Icons.calendar_today,
                          label: 'Joined',
                          value: dateFormat.format(student.createdAt)),
                    ],
                  ),

                  if (student.emergencyContact != null) ...[
                    const SizedBox(height: 16),
                    _InfoCard(
                      title: AppStrings.emergencyContact,
                      children: [
                        _InfoRow(
                            icon: Icons.person,
                            label: 'Name',
                            value: student.emergencyContact!.name),
                        _InfoRow(
                            icon: Icons.phone,
                            label: 'Phone',
                            value: student.emergencyContact!.phone),
                        _InfoRow(
                            icon: Icons.family_restroom,
                            label: 'Relation',
                            value: student.emergencyContact!.relation),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(
      BuildContext context, WidgetRef ref, String status) async {
    final service = ref.read(firestoreServiceProvider);
    final result = await service.updateRegistrationStatus(student.uid, status);
    result.fold(
      onSuccess: (_) {
        AppSnackbar.showSuccess(
            context, 'Student ${status == 'approved' ? 'approved' : 'rejected'} successfully.');
        context.pop();
      },
      onFailure: (f) {
        AppSnackbar.showError(context, f.message);
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
        children: [
          Text(title, style: AppTextStyles.h4()),
          const SizedBox(height: 12),
          ...children
              .expand((w) => [w, const Divider(height: 16)])
              .toList()
            ..removeLast(),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption()),
            Text(value, style: AppTextStyles.labelLarge()),
          ],
        ),
      ],
    );
  }
}
