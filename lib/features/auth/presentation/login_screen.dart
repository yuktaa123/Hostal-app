import 'package:flutter/material.dart';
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

/// Student login screen.
///
/// Supports email/password and Google Sign-In.
/// On success, navigates to [AppRoutes.splash] which re-runs the role check
/// and routes to the correct dashboard — keeping the back-stack clean.
/// Errors are surfaced via [AppSnackbar.showError].
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Clear any stale auth error left over from a previous attempt.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    // Reset so the next screen doesn't see a stale error state.
    ref.read(authNotifierProvider.notifier).reset();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    await ref.read(authNotifierProvider.notifier).signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    // If still mounted and no error, delegate final routing to splash.
    // The splash FutureProvider fetches role from Firestore and pushes the
    // correct dashboard — handles both student and warden edge cases.
    if (!mounted) return;
    final state = ref.read(authNotifierProvider);
    if (state.hasValue && !state.hasError) {
      context.go(AppRoutes.splash);
    }
  }

  Future<void> _signInWithGoogle() async {
    FocusScope.of(context).unfocus();

    await ref.read(authNotifierProvider.notifier).signInWithGoogle();

    if (!mounted) return;
    final state = ref.read(authNotifierProvider);
    if (state.hasValue && !state.hasError) {
      context.go(AppRoutes.splash);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    // Show error snackbar whenever the auth state transitions to an error.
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),

                // ── Header ─────────────────────────────────────
                _Header(),

                const SizedBox(height: 36),

                // ── Form ───────────────────────────────────────
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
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
                        onFieldSubmitted: (_) => FocusScope.of(context)
                            .requestFocus(_passwordFocus),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        label: AppStrings.password,
                        hint: 'Min. 8 characters',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: Validators.password,
                        onFieldSubmitted: (_) =>
                            isLoading ? null : _signInWithEmail(),
                      ),
                    ],
                  ),
                ),

                // ── Forgot password ────────────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isLoading
                        ? null
                        : () => context.go(AppRoutes.forgotPassword),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 8),
                    ),
                    child: Text(
                      AppStrings.forgotPassword,
                      style:
                          AppTextStyles.labelMedium(color: AppColors.primary),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ── Login button ───────────────────────────────
                AppButton(
                  label: AppStrings.login,
                  onPressed: isLoading ? null : _signInWithEmail,
                  isLoading: isLoading,
                ),

                const SizedBox(height: 24),

                // ── Divider ────────────────────────────────────
                Row(
                  children: [
                    const Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        AppStrings.orContinueWith,
                        style: AppTextStyles.bodySmall(),
                      ),
                    ),
                    const Expanded(child: Divider(thickness: 1)),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Google Sign-In button ──────────────────────
                _GoogleSignInButton(
                  onPressed: isLoading ? null : _signInWithGoogle,
                ),

                const SizedBox(height: 40),

                // ── Register link ──────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.dontHaveAccount,
                      style: AppTextStyles.bodyMedium(),
                    ),
                    GestureDetector(
                      onTap: isLoading
                          ? null
                          : () => context.go(AppRoutes.studentRegister),
                      child: Text(
                        AppStrings.register,
                        style:
                            AppTextStyles.labelLarge(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Header widget ─────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.home_work_rounded,
            size: 44,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(AppStrings.studentLogin, style: AppTextStyles.h1()),
        const SizedBox(height: 6),
        Text(
          'Welcome back to HostelEase',
          style: AppTextStyles.bodyMedium(),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ── Google Sign-In button ─────────────────────────────────────────────────

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          side: BorderSide(
            color: enabled ? AppColors.outline : AppColors.outlineVariant,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google 'G' badge
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.outlineVariant),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  'G',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: enabled
                        ? const Color(0xFF4285F4)
                        : AppColors.textDisabled,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              AppStrings.signInWithGoogle,
              style: AppTextStyles.button(
                color: enabled ? AppColors.textPrimary : AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
