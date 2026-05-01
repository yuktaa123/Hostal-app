import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import 'providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    await ref
        .read(authNotifierProvider.notifier)
        .sendPasswordReset(_emailController.text.trim());

    if (!mounted) return;
    final state = ref.read(authNotifierProvider);
    if (state.hasValue && !state.hasError) {
      setState(() => _emailSent = true);
      AppSnackbar.showSuccess(context, 'Password reset link sent to your email.');
    }
  }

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
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: _emailSent ? _buildSuccessState() : _buildFormState(isLoading),
          ),
        ),
      ),
    );
  }

  Widget _buildFormState(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 44,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text('Reset Password', style: AppTextStyles.h1()),
            const SizedBox(height: 8),
            Text(
              'Enter your registered email address and we\'ll send you a link to reset your password.',
              style: AppTextStyles.bodyMedium(),
              textAlign: TextAlign.center,
            ),
          ],
        ),

        const SizedBox(height: 36),

        Form(
          key: _formKey,
          child: AppTextField(
            controller: _emailController,
            label: AppStrings.email,
            hint: 'you@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            validator: Validators.email,
            onFieldSubmitted: (_) => isLoading ? null : _sendResetLink(),
          ),
        ),

        const SizedBox(height: 24),

        AppButton(
          label: AppStrings.sendResetLink,
          onPressed: isLoading ? null : _sendResetLink,
          isLoading: isLoading,
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.successContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            size: 52,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: 24),
        Text('Check Your Email', style: AppTextStyles.h1()),
        const SizedBox(height: 12),
        Text(
          'We\'ve sent a password reset link to\n${_emailController.text.trim()}',
          style: AppTextStyles.bodyMedium(),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        AppOutlinedButton(
          label: 'Back to Login',
          onPressed: () => context.pop(),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            setState(() => _emailSent = false);
            ref.read(authNotifierProvider.notifier).reset();
          },
          child: Text(
            'Didn\'t receive? Try again',
            style: AppTextStyles.labelMedium(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
