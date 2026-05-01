import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../models/complaint_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import 'providers/complaints_provider.dart';

class NewComplaintScreen extends ConsumerStatefulWidget {
  const NewComplaintScreen({super.key});

  @override
  ConsumerState<NewComplaintScreen> createState() => _NewComplaintScreenState();
}

class _NewComplaintScreenState extends ConsumerState<NewComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String _selectedCategory = AppConstants.complaintCategories.first;
  String? _photoPath;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (image != null) {
      setState(() => _photoPath = image.path);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userModel = ref.read(currentUserProvider).valueOrNull;

    String? photoUrl;
    if (_photoPath != null) {
      final storageService = ref.read(storageServiceProvider);
      final result = await storageService.uploadComplaintPhoto(
        complaintId: '${user.uid}_${DateTime.now().millisecondsSinceEpoch}',
        file: File(_photoPath!),
      );
      result.fold(
        onSuccess: (url) => photoUrl = url,
        onFailure: (_) {},
      );
    }

    final complaint = ComplaintModel(
      id: '',
      studentId: user.uid,
      category: _selectedCategory,
      description: _descriptionController.text.trim(),
      status: AppConstants.complaintPending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      photoUrl: photoUrl,
      studentName: userModel?.name,
      roomNumber: userModel?.roomId,
    );

    final success =
        await ref.read(createComplaintProvider.notifier).createComplaint(complaint);

    if (!mounted) return;
    if (success) {
      AppSnackbar.showSuccess(context, 'Complaint submitted successfully.');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final createState = ref.watch(createComplaintProvider);
    final isLoading = createState.isLoading;

    ref.listen<AsyncValue<void>>(createComplaintProvider, (prev, next) {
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
        title: Text(AppStrings.raiseComplaint, style: AppTextStyles.h2(color: AppColors.white)),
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
              // Category dropdown
              AppDropdownField<String>(
                label: AppStrings.complaintCategory,
                value: _selectedCategory,
                prefixIcon: Icons.category_outlined,
                items: AppConstants.complaintCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),

              const SizedBox(height: 20),

              // Description
              AppTextField(
                controller: _descriptionController,
                label: AppStrings.complaintDescription,
                hint: 'Describe the issue in detail...',
                prefixIcon: Icons.description_outlined,
                maxLines: 5,
                minLines: 3,
                maxLength: 500,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(10, label: 'Description'),
                ]),
              ),

              const SizedBox(height: 20),

              // Photo upload
              Text('Attach Photo (Optional)',
                  style: AppTextStyles.labelLarge()),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickPhoto,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: _photoPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                _photoPath!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.image, size: 40,
                                      color: AppColors.textTertiary),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.black54,
                                  child: IconButton(
                                    icon: const Icon(Icons.close,
                                        size: 16, color: Colors.white),
                                    onPressed: () =>
                                        setState(() => _photoPath = null),
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_photo_alternate_outlined,
                                size: 36, color: AppColors.textTertiary),
                            const SizedBox(height: 8),
                            Text(AppStrings.uploadPhoto,
                                style: AppTextStyles.bodySmall()),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 32),

              AppButton(
                label: AppStrings.submitComplaint,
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
