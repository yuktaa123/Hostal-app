import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../models/leave_request_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import 'providers/leave_provider.dart';

class NewLeaveScreen extends ConsumerStatefulWidget {
  const NewLeaveScreen({super.key});

  @override
  ConsumerState<NewLeaveScreen> createState() => _NewLeaveScreenState();
}

class _NewLeaveScreenState extends ConsumerState<NewLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fromDate == null || _toDate == null) {
      AppSnackbar.showError(context, 'Please select both From and To dates.');
      return;
    }
    FocusScope.of(context).unfocus();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userModel = ref.read(currentUserProvider).valueOrNull;

    final request = LeaveRequestModel(
      id: '',
      studentId: user.uid,
      fromDate: _fromDate!,
      toDate: _toDate!,
      reason: _reasonController.text.trim(),
      status: AppConstants.leavePending,
      createdAt: DateTime.now(),
      studentName: userModel?.name,
      roomNumber: userModel?.roomId,
    );

    final success =
        await ref.read(createLeaveProvider.notifier).createLeaveRequest(request);

    if (!mounted) return;
    if (success) {
      AppSnackbar.showSuccess(context, 'Leave request submitted successfully.');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final createState = ref.watch(createLeaveProvider);
    final isLoading = createState.isLoading;

    ref.listen<AsyncValue<void>>(createLeaveProvider, (prev, next) {
      if (prev?.isLoading == true) {
        next.whenOrNull(
          error: (error, _) {
            final msg =
                error is AppFailure ? error.message : AppStrings.errorGeneric;
            AppSnackbar.showError(context, msg);
          },
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.applyLeave, style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // From date
              AppDateField(
                label: AppStrings.fromDate,
                value: _fromDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                onDateSelected: (date) {
                  setState(() {
                    _fromDate = date;
                    if (_toDate != null && _toDate!.isBefore(date)) {
                      _toDate = date;
                    }
                  });
                },
                validator: (_) =>
                    _fromDate == null ? 'Please select a from date' : null,
              ),

              const SizedBox(height: 20),

              // To date
              AppDateField(
                label: AppStrings.toDate,
                value: _toDate,
                firstDate: _fromDate ?? DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                onDateSelected: (date) => setState(() => _toDate = date),
                validator: (_) =>
                    _toDate == null ? 'Please select a to date' : null,
              ),

              if (_fromDate != null && _toDate != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Duration: ${_toDate!.difference(_fromDate!).inDays + 1} day(s)',
                        style:
                            AppTextStyles.labelMedium(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Reason
              AppTextField(
                controller: _reasonController,
                label: AppStrings.reason,
                hint: 'Reason for leave...',
                prefixIcon: Icons.notes,
                maxLines: 4,
                minLines: 3,
                maxLength: 300,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(5, label: 'Reason'),
                ]),
              ),

              const SizedBox(height: 32),

              AppButton(
                label: AppStrings.submit,
                onPressed: isLoading ? null : _submit,
                isLoading: isLoading,
                icon: Icons.send_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
