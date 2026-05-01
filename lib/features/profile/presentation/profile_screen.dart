import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/shimmer_loading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.profile, style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.go(AppRoutes.studentEditProfile),
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('User not found'));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Profile header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.white,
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
                      const SizedBox(height: 16),
                      Text(user.name,
                          style: AppTextStyles.h1(color: AppColors.white)),
                      const SizedBox(height: 4),
                      Text(user.email,
                          style:
                              AppTextStyles.bodyMedium(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: AppTextStyles.badge(color: AppColors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Info cards
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InfoCard(
                        title: 'Personal Information',
                        children: [
                          _InfoRow(
                              icon: Icons.phone,
                              label: 'Phone',
                              value: user.phone.isEmpty
                                  ? 'Not set'
                                  : user.phone),
                          _InfoRow(
                              icon: Icons.meeting_room,
                              label: 'Room',
                              value: user.roomId ?? 'Not assigned'),
                          _InfoRow(
                              icon: Icons.verified_user,
                              label: 'Status',
                              value: user.registrationStatus.toUpperCase()),
                        ],
                      ),

                      const SizedBox(height: 16),

                      if (user.emergencyContact != null)
                        _InfoCard(
                          title: AppStrings.emergencyContact,
                          children: [
                            _InfoRow(
                                icon: Icons.person,
                                label: 'Name',
                                value: user.emergencyContact!.name),
                            _InfoRow(
                                icon: Icons.phone,
                                label: 'Phone',
                                value: user.emergencyContact!.phone),
                            _InfoRow(
                                icon: Icons.family_restroom,
                                label: 'Relation',
                                value: user.emergencyContact!.relation),
                          ],
                        ),

                      const SizedBox(height: 24),

                      // Logout button
                      AppOutlinedButton(
                        label: AppStrings.logout,
                        icon: Icons.logout,
                        color: AppColors.error,
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Logout'),
                              content: const Text(
                                  'Are you sure you want to logout?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text(AppStrings.cancel),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(AppStrings.logout,
                                      style: TextStyle(color: AppColors.error)),
                                ),
                              ],
                            ),
                          );

                          if (confirmed == true) {
                            await ref
                                .read(authNotifierProvider.notifier)
                                .signOut();
                          }
                        },
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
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
          ...children
              .expand((w) => [w, const Divider(height: 16)])
              .toList()
            ..removeLast(),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption()),
            Text(value, style: AppTextStyles.labelLarge()),
          ],
        ),
      ],
    );
  }
}
