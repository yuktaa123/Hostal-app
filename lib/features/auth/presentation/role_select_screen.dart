import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';

/// Landing screen shown to unauthenticated users.
/// The user chooses whether they are a student or staff/warden, which
/// routes them to the appropriate login screen.
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // ── Logo ──────────────────────────────────────
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    size: 46,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  AppConstants.appName,
                  style: AppTextStyles.h1(),
                ),

                const SizedBox(height: 8),

                Text(
                  'Choose how you\'d like to continue',
                  style: AppTextStyles.bodyMedium(),
                  textAlign: TextAlign.center,
                ),

                const Spacer(flex: 3),

                // ── Student card ───────────────────────────────
                _RoleCard(
                  icon: Icons.school_outlined,
                  title: 'Student / Guest',
                  subtitle: 'Manage your room, fees, leave & complaints',
                  iconColor: AppColors.primary,
                  iconBackground: AppColors.primaryContainer,
                  arrowColor: AppColors.primary,
                  onTap: () => context.go(AppRoutes.studentLogin),
                ),

                const SizedBox(height: 16),

                // ── Warden / Staff card ────────────────────────
                _RoleCard(
                  icon: Icons.manage_accounts_outlined,
                  title: AppStrings.wardenLogin,
                  subtitle: 'Manage students, rooms & hostel operations',
                  iconColor: AppColors.secondary,
                  iconBackground: AppColors.secondaryContainer,
                  arrowColor: AppColors.secondary,
                  onTap: () => context.go(AppRoutes.wardenLogin),
                ),

                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Role selection card ────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.iconBackground,
    required this.arrowColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Color iconBackground;
  final Color arrowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
            boxShadow: AppColors.cardShadow,
          ),
          child: Row(
            children: [
              // Icon badge
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),

              const SizedBox(width: 16),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.h4()),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Arrow
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: arrowColor,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
