import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import 'providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _emergencyRelationController = TextEditingController();
  bool _initialized = false;

  void _initFromUser(UserModel user) {
    if (_initialized) return;
    _initialized = true;
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    if (user.emergencyContact != null) {
      _emergencyNameController.text = user.emergencyContact!.name;
      _emergencyPhoneController.text = user.emergencyContact!.phone;
      _emergencyRelationController.text = user.emergencyContact!.relation;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _emergencyRelationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final currentUser = ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;

    EmergencyContact? emergencyContact;
    if (_emergencyNameController.text.trim().isNotEmpty) {
      emergencyContact = EmergencyContact(
        name: _emergencyNameController.text.trim(),
        phone: _emergencyPhoneController.text.trim(),
        relation: _emergencyRelationController.text.trim(),
      );
    }

    final updatedUser = currentUser.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      emergencyContact: emergencyContact,
    );

    final success =
        await ref.read(profileNotifierProvider.notifier).updateProfile(updatedUser);

    if (!mounted) return;
    if (success) {
      AppSnackbar.showSuccess(context, 'Profile updated successfully.');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final profileState = ref.watch(profileNotifierProvider);
    final isLoading = profileState.isLoading;

    ref.listen<AsyncValue<void>>(profileNotifierProvider, (prev, next) {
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
        title: Text(AppStrings.editProfile,
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) return const Center(child: Text('User not found'));
          _initFromUser(user);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Avatar
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: AppColors.primaryContainer,
                          backgroundImage: user.profilePicUrl != null
                              ? NetworkImage(user.profilePicUrl!)
                              : null,
                          child: user.profilePicUrl == null
                              ? Text(
                                  user.name.isNotEmpty
                                      ? user.name[0].toUpperCase()
                                      : '?',
                                  style: AppTextStyles.displayLarge(
                                      color: AppColors.primary),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.primary,
                            child: const Icon(Icons.camera_alt,
                                size: 16, color: AppColors.white),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Name
                  AppTextField(
                    controller: _nameController,
                    label: AppStrings.fullName,
                    prefixIcon: Icons.person_outline,
                    validator: Validators.name,
                  ),

                  const SizedBox(height: 16),

                  // Email (read-only)
                  AppTextField(
                    initialValue: user.email,
                    label: AppStrings.email,
                    prefixIcon: Icons.email_outlined,
                    readOnly: true,
                    enabled: false,
                  ),

                  const SizedBox(height: 16),

                  // Phone
                  AppTextField(
                    controller: _phoneController,
                    label: AppStrings.phone,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: Validators.phone,
                  ),

                  const SizedBox(height: 28),

                  // Emergency contact section
                  Text(AppStrings.emergencyContact,
                      style: AppTextStyles.h3()),
                  const SizedBox(height: 16),

                  AppTextField(
                    controller: _emergencyNameController,
                    label: 'Contact Name',
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),

                  AppTextField(
                    controller: _emergencyPhoneController,
                    label: 'Contact Phone',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),

                  AppTextField(
                    controller: _emergencyRelationController,
                    label: 'Relation',
                    prefixIcon: Icons.family_restroom,
                  ),

                  const SizedBox(height: 32),

                  AppButton(
                    label: AppStrings.saveChanges,
                    onPressed: isLoading ? null : _save,
                    isLoading: isLoading,
                    icon: Icons.check,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
