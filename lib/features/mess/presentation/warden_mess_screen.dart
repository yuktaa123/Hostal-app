import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/mess_menu_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/mess_provider.dart';

class WardenMessScreen extends ConsumerStatefulWidget {
  const WardenMessScreen({super.key});

  @override
  ConsumerState<WardenMessScreen> createState() => _WardenMessScreenState();
}

class _WardenMessScreenState extends ConsumerState<WardenMessScreen> {
  final Map<String, Map<String, TextEditingController>> _controllers = {};
  bool _isSubmitting = false;
  bool _initialized = false;

  @override
  void dispose() {
    for (final dayMap in _controllers.values) {
      for (final c in dayMap.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  void _initControllers(MessMenuModel? menu) {
    if (_initialized) return;
    _initialized = true;

    for (final day in AppConstants.daysOfWeek) {
      final dayMenu = menu?.getDay(day);
      _controllers[day] = {
        'breakfast': TextEditingController(text: dayMenu?.breakfast ?? ''),
        'lunch': TextEditingController(text: dayMenu?.lunch ?? ''),
        'dinner': TextEditingController(text: dayMenu?.dinner ?? ''),
      };
    }
  }

  Future<void> _save() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final menuMap = <String, DayMenu>{};
    for (final day in AppConstants.daysOfWeek) {
      menuMap[day] = DayMenu(
        breakfast: _controllers[day]!['breakfast']!.text.trim(),
        lunch: _controllers[day]!['lunch']!.text.trim(),
        dinner: _controllers[day]!['dinner']!.text.trim(),
      );
    }

    // Get Monday of current week
    final now = DateTime.now();
    final weekday = now.weekday;
    final monday = DateTime(now.year, now.month, now.day - (weekday - 1));

    final menu = MessMenuModel(
      id: DateFormat('yyyy-MM-dd').format(monday),
      weekStartDate: monday,
      menu: menuMap,
    );

    final service = ref.read(firestoreServiceProvider);
    final result = await service.saveMessMenu(menu);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.fold(
      onSuccess: (_) => AppSnackbar.showSuccess(context, 'Menu saved successfully.'),
      onFailure: (f) => AppSnackbar.showError(context, f.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuAsync = ref.watch(messMenuProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Mess Management', style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSubmitting ? null : _save,
          ),
        ],
      ),
      body: menuAsync.when(
        loading: () => const ShimmerListView(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (menu) {
          _initControllers(menu);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.restaurant_menu, color: AppColors.white),
                    const SizedBox(width: 12),
                    Text('Edit Weekly Menu', style: AppTextStyles.h3(color: AppColors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              ...AppConstants.daysOfWeek.map((day) {
                final displayDay = day[0].toUpperCase() + day.substring(1);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayDay, style: AppTextStyles.h4()),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _controllers[day]!['breakfast'],
                        label: AppStrings.breakfast,
                        prefixIcon: Icons.wb_sunny_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: _controllers[day]!['lunch'],
                        label: AppStrings.lunch,
                        prefixIcon: Icons.wb_cloudy_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: _controllers[day]!['dinner'],
                        label: AppStrings.dinner,
                        prefixIcon: Icons.nights_stay_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 16),
              AppButton(
                label: 'Save Menu',
                onPressed: _isSubmitting ? null : _save,
                isLoading: _isSubmitting,
                icon: Icons.save,
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
