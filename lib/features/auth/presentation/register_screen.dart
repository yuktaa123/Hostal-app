import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import 'providers/auth_provider.dart';

/// Student self-registration screen.
///
/// Collects name, email, phone, password, and confirm password.
/// Delegates account creation to [AuthNotifier.registerStudent] which writes
/// both the Firebase Auth user and the Firestore [users/{uid}] document
/// (role: "student", registrationStatus: "pending").
///
/// On success navigates to [AppRoutes.splash] so the role-check logic routes
/// to the student dashboard and keeps the back-stack clean.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    ref.read(authNotifierProvider.notifier).reset();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    await ref.read(authNotifierProvider.notifier).registerStudent(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phone: _phoneController.text.trim(),
        );

    if (!mounted) return;
    final state = ref.read(authNotifierProvider);
    if (state.hasValue && !state.hasError) {
      // Show a brief confirmation, then let splash handle the routing.
      AppSnackbar.showSuccess(context, 'Account created! Welcome aboard 🎉');
      context.go(AppRoutes.splash);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    ref.listen<AsyncValue<void>>(authNotifierProvider, (previous, next) {
      if (previous?.isLoading == true) {
        next.whenOrNull(
          error: (error, _) {
            final message =
                error is AppFailure ? error.message : AppStrings.errorGeneric;
            AppSnackbar.showError(context, message);
          },
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed:
              isLoading ? null : () => context.go(AppRoutes.studentLogin),
          tooltip: 'Back to Login',
        ),
        title: Text(AppStrings.register, style: AppTextStyles.h3()),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),

              // ── Sub-header ─────────────────────────────────
              Text(
                'Create your student account',
                style: AppTextStyles.bodyMedium(),
              ),

              const SizedBox(height: 28),

              // ── Form ───────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Full name
                    AppTextField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      label: AppStrings.fullName,
                      hint: 'e.g. Priya Sharma',
                      prefixIcon: Icons.person_outline,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: Validators.name,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_emailFocus),
                    ),

                    const SizedBox(height: 16),

                    // Email
                    AppTextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      label: AppStrings.email,
                      hint: 'you@example.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      validator: Validators.email,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_phoneFocus),
                    ),

                    const SizedBox(height: 16),

                    // Phone
                    AppTextField(
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      label: AppStrings.phone,
                      hint: '9876543210',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: Validators.phone,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_passwordFocus),
                    ),

                    const SizedBox(height: 16),

                    // Password
                    AppTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      label: AppStrings.password,
                      hint: 'Min. 8 characters',
                      prefixIcon: Icons.lock_outline,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                      onFieldSubmitted: (_) => FocusScope.of(context)
                          .requestFocus(_confirmPasswordFocus),
                    ),

                    const SizedBox(height: 16),

                    // Confirm password
                    // Validator closure is evaluated at validation time so it
                    // always reads the current value of _passwordController.
                    AppTextField(
                      controller: _confirmPasswordController,
                      focusNode: _confirmPasswordFocus,
                      label: AppStrings.confirmPassword,
                      hint: 'Re-enter your password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.validationRequired;
                        }
                        if (value != _passwordController.text) {
                          return AppStrings.validationPasswordMatch;
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) =>
                          isLoading ? null : _register(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Register button ────────────────────────────
              AppButton(
                label: AppStrings.register,
                onPressed: isLoading ? null : _register,
                isLoading: isLoading,
              ),

              const SizedBox(height: 24),

              // ── Pending note ───────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.warningLight.withOpacity(0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.warning,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.registrationPending,
                        style: AppTextStyles.bodySmall(
                            color: AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Login link ─────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.alreadyHaveAccount,
                    style: AppTextStyles.bodyMedium(),
                  ),
                  GestureDetector(
                    onTap: isLoading
                        ? null
                        : () => context.go(AppRoutes.studentLogin),
                    child: Text(
                      AppStrings.login,
                      style: AppTextStyles.labelLarge(
                          color: AppColors.primary),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
