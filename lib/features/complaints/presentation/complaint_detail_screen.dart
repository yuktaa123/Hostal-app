import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/complaint_model.dart';


class ComplaintDetailScreen extends ConsumerWidget {
  const ComplaintDetailScreen({super.key, required this.complaint});
  final ComplaintModel complaint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    Color statusColor;
    Color statusBgColor;
    IconData statusIcon;

    switch (complaint.status) {
      case 'Resolved':
        statusColor = AppColors.success;
        statusBgColor = AppColors.successContainer;
        statusIcon = Icons.check_circle;
        break;
      case 'In Progress':
        statusColor = AppColors.warning;
        statusBgColor = AppColors.warningContainer;
        statusIcon = Icons.autorenew;
        break;
      default:
        statusColor = AppColors.error;
        statusBgColor = AppColors.errorContainer;
        statusIcon = Icons.pending;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Complaint Details', style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [statusColor.withOpacity(0.1), statusBgColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(statusIcon, color: statusColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current Status', style: AppTextStyles.bodySmall()),
                        const SizedBox(height: 4),
                        Text(
                          complaint.status,
                          style: AppTextStyles.h2(color: statusColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Details card
            _DetailCard(
              title: 'Complaint Information',
              children: [
                _DetailRow(
                    icon: Icons.category_outlined,
                    label: 'Category',
                    value: complaint.category),
                const Divider(height: 20),
                _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Submitted',
                    value: dateFormat.format(complaint.createdAt)),
                const Divider(height: 20),
                _DetailRow(
                    icon: Icons.update,
                    label: 'Last Updated',
                    value: dateFormat.format(complaint.updatedAt)),
              ],
            ),

            const SizedBox(height: 16),

            // Description card
            _DetailCard(
              title: 'Description',
              children: [
                Text(complaint.description, style: AppTextStyles.bodyMedium()),
              ],
            ),

            // Photo
            if (complaint.photoUrl != null) ...[
              const SizedBox(height: 16),
              _DetailCard(
                title: 'Attached Photo',
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      complaint.photoUrl!,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 200,
                        color: AppColors.surfaceVariant,
                        child: const Center(
                          child: Icon(Icons.broken_image,
                              size: 48, color: AppColors.textTertiary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // Resolution note
            if (complaint.resolutionNote != null &&
                complaint.resolutionNote!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _DetailCard(
                title: 'Resolution Note',
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle,
                            color: AppColors.success, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            complaint.resolutionNote!,
                            style:
                                AppTextStyles.bodyMedium(color: AppColors.success),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.children});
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
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
        Icon(icon, size: 20, color: AppColors.textTertiary),
        const SizedBox(width: 10),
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
