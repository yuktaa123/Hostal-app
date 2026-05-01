import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/leave_request_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';

/// Streams all leave requests for warden.
final allLeaveRequestsProvider =
    StreamProvider.autoDispose<List<LeaveRequestModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchAllLeaveRequests();
});

class WardenLeaveScreen extends ConsumerStatefulWidget {
  const WardenLeaveScreen({super.key});

  @override
  ConsumerState<WardenLeaveScreen> createState() => _WardenLeaveScreenState();
}

class _WardenLeaveScreenState extends ConsumerState<WardenLeaveScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final leaveAsync = ref.watch(allLeaveRequestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Leave Approvals',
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
                _Chip(
                    label: 'All',
                    isSelected: _statusFilter == null,
                    onTap: () => setState(() => _statusFilter = null)),
                const SizedBox(width: 8),
                _Chip(
                    label: 'Pending',
                    isSelected:
                        _statusFilter == AppConstants.leavePending,
                    onTap: () => setState(
                        () => _statusFilter = AppConstants.leavePending),
                    color: AppColors.warning),
                const SizedBox(width: 8),
                _Chip(
                    label: 'Approved',
                    isSelected:
                        _statusFilter == AppConstants.leaveApproved,
                    onTap: () => setState(
                        () => _statusFilter = AppConstants.leaveApproved),
                    color: AppColors.success),
                const SizedBox(width: 8),
                _Chip(
                    label: 'Rejected',
                    isSelected:
                        _statusFilter == AppConstants.leaveRejected,
                    onTap: () => setState(
                        () => _statusFilter = AppConstants.leaveRejected),
                    color: AppColors.error),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(allLeaveRequestsProvider),
              child: leaveAsync.when(
                loading: () => const ShimmerListView(),
                error: (e, _) => ErrorStateWidget(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(allLeaveRequestsProvider),
                ),
                data: (requests) {
                  final filtered = _statusFilter == null
                      ? requests
                      : requests
                          .where((r) => r.status == _statusFilter)
                          .toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 100),
                        EmptyStateWidget(
                          title: 'No leave requests',
                          icon: Icons.event_available,
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) =>
                        _LeaveRequestCard(request: filtered[i]),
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

class _Chip extends StatelessWidget {
  const _Chip({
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

class _LeaveRequestCard extends ConsumerStatefulWidget {
  const _LeaveRequestCard({required this.request});
  final LeaveRequestModel request;

  @override
  ConsumerState<_LeaveRequestCard> createState() =>
      _LeaveRequestCardState();
}

class _LeaveRequestCardState extends ConsumerState<_LeaveRequestCard> {
  bool _isUpdating = false;
  final _remarksController = TextEditingController();

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String status) async {
    if (_isUpdating) return;
    setState(() => _isUpdating = true);

    final service = ref.read(firestoreServiceProvider);
    final result = await service.updateLeaveStatus(
      widget.request.id,
      status: status,
      wardenRemarks: _remarksController.text.trim().isNotEmpty
          ? _remarksController.text.trim()
          : null,
    );

    if (!mounted) return;
    setState(() => _isUpdating = false);

    result.fold(
      onSuccess: (_) => AppSnackbar.showSuccess(
          context, 'Leave ${status == 'approved' ? 'approved' : 'rejected'}'),
      onFailure: (f) => AppSnackbar.showError(context, f.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final dateFormat = DateFormat('dd MMM');
    final fromStr = dateFormat.format(request.fromDate);
    final toStr = dateFormat.format(request.toDate);

    Color statusColor;
    switch (request.status) {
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (request.studentName != null)
                        Text(request.studentName!,
                            style: AppTextStyles.labelLarge()),
                      Text('$fromStr - $toStr (${request.durationDays} days)',
                          style: AppTextStyles.bodySmall()),
                    ],
                  ),
                ),
                StatusBadge(
                  label: request.status.toUpperCase(),
                  color: statusColor,
                  backgroundColor: statusColor.withOpacity(0.15),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(request.reason, style: AppTextStyles.bodyMedium()),

            if (request.isPending) ...[
              const Divider(height: 20),
              AppTextField(
                controller: _remarksController,
                label: 'Remarks (optional)',
                hint: 'Add a remark...',
                maxLines: 2,
                minLines: 1,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppOutlinedButton(
                      label: AppStrings.reject,
                      icon: Icons.close,
                      color: AppColors.error,
                      height: 42,
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(AppConstants.leaveRejected),
                      isLoading: _isUpdating,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: AppStrings.approve,
                      icon: Icons.check,
                      backgroundColor: AppColors.success,
                      height: 42,
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(AppConstants.leaveApproved),
                      isLoading: _isUpdating,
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
