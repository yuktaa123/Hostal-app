import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/mess_menu_model.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/mess_provider.dart';

class MessMenuScreen extends ConsumerWidget {
  const MessMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(messMenuProvider);
    final today = DateFormat('EEEE').format(DateTime.now()).toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.messMenu, style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(messMenuProvider),
        child: menuAsync.when(
          loading: () => const ShimmerListView(),
          error: (e, _) => ErrorStateWidget(
            message: e.toString(),
            onRetry: () => ref.invalidate(messMenuProvider),
          ),
          data: (menu) {
            if (menu == null) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  EmptyStateWidget(
                    title: 'No Menu Available',
                    subtitle: 'The mess menu for this week hasn\'t been set yet.',
                    icon: Icons.restaurant_menu,
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Week header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: AppColors.white, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Week of ${DateFormat('dd MMM yyyy').format(menu.weekStartDate)}',
                        style: AppTextStyles.labelLarge(color: AppColors.white),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Day cards
                ...AppConstants.daysOfWeek.map((day) {
                  final dayMenu = menu.getDay(day);
                  final isToday = day == today;

                  return _DayMenuCard(
                    day: day,
                    dayMenu: dayMenu,
                    isToday: isToday,
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DayMenuCard extends StatelessWidget {
  const _DayMenuCard({
    required this.day,
    required this.dayMenu,
    required this.isToday,
  });
  final String day;
  final DayMenu? dayMenu;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final displayDay = day[0].toUpperCase() + day.substring(1);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isToday ? AppColors.primaryContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: isToday
            ? Border.all(color: AppColors.primary, width: 2)
            : Border.all(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(displayDay, style: AppTextStyles.h4()),
                if (isToday) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('TODAY',
                        style: AppTextStyles.overline(color: AppColors.white)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (dayMenu == null)
              Text('Menu not set',
                  style: AppTextStyles.bodySmall())
            else ...[
              _MealRow(
                icon: Icons.wb_sunny_outlined,
                meal: AppStrings.breakfast,
                items: dayMenu!.breakfast,
                color: AppColors.warning,
              ),
              const Divider(height: 16),
              _MealRow(
                icon: Icons.wb_cloudy_outlined,
                meal: AppStrings.lunch,
                items: dayMenu!.lunch,
                color: AppColors.success,
              ),
              const Divider(height: 16),
              _MealRow(
                icon: Icons.nights_stay_outlined,
                meal: AppStrings.dinner,
                items: dayMenu!.dinner,
                color: AppColors.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.icon,
    required this.meal,
    required this.items,
    required this.color,
  });
  final IconData icon;
  final String meal;
  final String items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal, style: AppTextStyles.labelMedium(color: color)),
              const SizedBox(height: 2),
              Text(items, style: AppTextStyles.bodyMedium()),
            ],
          ),
        ),
      ],
    );
  }
}
