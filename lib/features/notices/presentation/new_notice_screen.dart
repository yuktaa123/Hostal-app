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
import '../../../models/notice_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';

class NewNoticeScreen extends ConsumerStatefulWidget {
  const NewNoticeScreen({super.key});

  @override
  ConsumerState<NewNoticeScreen> createState() => _NewNoticeScreenState();
}

class _NewNoticeScreenState extends ConsumerState<NewNoticeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = AppConstants.noticeCategories.first;
  bool _isUrgent = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    setState(() => _isSubmitting = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final userModel = ref.read(currentUserProvider).valueOrNull;

    final notice = NoticeModel(
      id: '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      postedBy: user.uid,
      postedByName: userModel?.name,
      createdAt: DateTime.now(),
      isUrgent: _isUrgent,
    );

    final service = ref.read(firestoreServiceProvider);
    final result = await service.createNotice(notice);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.fold(
      onSuccess: (_) {
        AppSnackbar.showSuccess(context, 'Notice posted successfully.');
        context.pop();
      },
      onFailure: (f) => AppSnackbar.showError(context, f.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.postNotice,
            style: AppTextStyles.h2(color: AppColors.white)),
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
              AppTextField(
                controller: _titleController,
                label: AppStrings.noticeTitle,
                hint: 'Enter notice title...',
                prefixIcon: Icons.title,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(3, label: 'Title'),
                ]),
              ),

              const SizedBox(height: 20),

              AppDropdownField<String>(
                label: AppStrings.noticeCategory,
                value: _selectedCategory,
                prefixIcon: Icons.category_outlined,
                items: AppConstants.noticeCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),

              const SizedBox(height: 20),

              AppTextField(
                controller: _descriptionController,
                label: AppStrings.noticeDescription,
                hint: 'Write the notice content...',
                prefixIcon: Icons.description_outlined,
                maxLines: 8,
                minLines: 4,
                maxLength: 1000,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(10, label: 'Description'),
                ]),
              ),

              const SizedBox(height: 16),

              // Urgent toggle
              SwitchListTile(
                title: Text(AppStrings.markAsUrgent,
                    style: AppTextStyles.labelLarge()),
                subtitle: Text(
                  'Urgent notices send push notifications to all students.',
                  style: AppTextStyles.bodySmall(),
                ),
                value: _isUrgent,
                onChanged: (val) => setState(() => _isUrgent = val),
                activeColor: AppColors.error,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 24),

              AppButton(
                label: 'Post Notice',
                onPressed: _isSubmitting ? null : _submit,
                isLoading: _isSubmitting,
                icon: Icons.send_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
