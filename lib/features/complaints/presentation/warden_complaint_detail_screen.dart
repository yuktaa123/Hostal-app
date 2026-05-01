import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/complaint_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';

class WardenComplaintDetailScreen extends ConsumerStatefulWidget {
  const WardenComplaintDetailScreen({super.key, required this.complaint});
  final ComplaintModel complaint;

  @override
  ConsumerState<WardenComplaintDetailScreen> createState() =>
      _WardenComplaintDetailScreenState();
}

class _WardenComplaintDetailScreenState
    extends ConsumerState<WardenComplaintDetailScreen> {
  final _resolutionController = TextEditingController();
  bool _isUpdating = false;

  @override
  void dispose() {
    _resolutionController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String status) async {
    if (_isUpdating) return;
    setState(() => _isUpdating = true);

    final service = ref.read(firestoreServiceProvider);
    final result = await service.updateComplaintStatus(
      widget.complaint.id,
      status: status,
      resolutionNote: _resolutionController.text.trim().isNotEmpty
          ? _resolutionController.text.trim()
          : null,
    );

    if (!mounted) return;
    setState(() => _isUpdating = false);

    result.fold(
      onSuccess: (_) {
        AppSnackbar.showSuccess(context, 'Status updated to $status');
        context.pop();
      },
      onFailure: (f) => AppSnackbar.showError(context, f.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complaint = widget.complaint;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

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

    return Scaffold(
      appBar: AppBar(
        title: Text('Complaint Details',
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.flag, color: statusColor, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Current Status',
                          style: AppTextStyles.bodySmall()),
                      Text(complaint.status,
                          style: AppTextStyles.h3(color: statusColor)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Details
            _Card(
              title: 'Details',
              children: [
                _Row(label: 'Category', value: complaint.category),
                _Row(label: 'Submitted', value: dateFormat.format(complaint.createdAt)),
                if (complaint.studentName != null)
                  _Row(label: 'Student', value: complaint.studentName!),
                if (complaint.roomNumber != null)
                  _Row(label: 'Room', value: complaint.roomNumber!),
              ],
            ),

            const SizedBox(height: 16),

            _Card(
              title: 'Description',
              children: [
                Text(complaint.description, style: AppTextStyles.bodyMedium()),
              ],
            ),

            if (complaint.photoUrl != null) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  complaint.photoUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: AppColors.surfaceVariant,
                    child: const Center(
                        child: Icon(Icons.broken_image, size: 48)),
                  ),
                ),
              ),
            ],

            // Update section
            if (!complaint.isResolved) ...[
              const SizedBox(height: 24),
              Text('Update Status', style: AppTextStyles.h3()),
              const SizedBox(height: 12),

              AppTextField(
                controller: _resolutionController,
                label: 'Resolution Note (optional)',
                hint: 'Add a note about the resolution...',
                maxLines: 3,
                minLines: 2,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  if (complaint.isPending) ...[
                    Expanded(
                      child: AppButton(
                        label: 'In Progress',
                        icon: Icons.autorenew,
                        backgroundColor: AppColors.warning,
                        onPressed: _isUpdating
                            ? null
                            : () => _updateStatus(
                                AppConstants.complaintInProgress),
                        isLoading: _isUpdating,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: AppButton(
                      label: 'Resolve',
                      icon: Icons.check_circle,
                      backgroundColor: AppColors.success,
                      onPressed: _isUpdating
                          ? null
                          : () =>
                              _updateStatus(AppConstants.complaintResolved),
                      isLoading: _isUpdating,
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

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});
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

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium()),
          Text(value, style: AppTextStyles.labelLarge()),
        ],
      ),
    );
  }
}
