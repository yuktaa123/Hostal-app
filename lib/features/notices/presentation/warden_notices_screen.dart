import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/notice_model.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/notices_provider.dart';

class WardenNoticesScreen extends ConsumerWidget {
  const WardenNoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Notice Management',
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(AppRoutes.wardenNewNotice),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Post Notice'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(noticesStreamProvider),
        child: noticesAsync.when(
          loading: () => const ShimmerListView(),
          error: (e, _) => ErrorStateWidget(
            message: e.toString(),
            onRetry: () => ref.invalidate(noticesStreamProvider),
          ),
          data: (notices) {
            if (notices.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  EmptyStateWidget(
                    title: AppStrings.emptyNotices,
                    icon: Icons.campaign_outlined,
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notices.length,
              itemBuilder: (_, i) => _NoticeCard(notice: notices[i]),
            );
          },
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});
  final NoticeModel notice;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy').format(notice.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.surface,
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Row(
          children: [
            if (notice.isUrgent)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('URGENT',
                    style: AppTextStyles.overline(color: AppColors.error)),
              ),
            Expanded(
                child:
                    Text(notice.title, style: AppTextStyles.labelLarge())),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notice.description,
                style: AppTextStyles.bodySmall(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(dateStr, style: AppTextStyles.caption()),
          ],
        ),
        trailing: StatusBadge(
          label: notice.category,
          color: AppColors.primary,
          backgroundColor: AppColors.primaryContainer,
        ),
      ),
    );
  }
}
