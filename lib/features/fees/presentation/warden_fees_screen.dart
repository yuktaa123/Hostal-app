import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/fee_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';

/// Streams all fees for warden view.
final allFeesProvider = StreamProvider.autoDispose<List<FeeModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchAllFees();
});

class WardenFeesScreen extends ConsumerStatefulWidget {
  const WardenFeesScreen({super.key});

  @override
  ConsumerState<WardenFeesScreen> createState() => _WardenFeesScreenState();
}

class _WardenFeesScreenState extends ConsumerState<WardenFeesScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final feesAsync = ref.watch(allFeesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Fee Management', style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _Chip(label: 'All', isSelected: _statusFilter == null,
                    onTap: () => setState(() => _statusFilter = null)),
                const SizedBox(width: 8),
                _Chip(label: 'Unpaid', isSelected: _statusFilter == 'unpaid',
                    onTap: () => setState(() => _statusFilter = 'unpaid'),
                    color: AppColors.error),
                const SizedBox(width: 8),
                _Chip(label: 'Partial', isSelected: _statusFilter == 'partial',
                    onTap: () => setState(() => _statusFilter = 'partial'),
                    color: AppColors.warning),
                const SizedBox(width: 8),
                _Chip(label: 'Paid', isSelected: _statusFilter == 'paid',
                    onTap: () => setState(() => _statusFilter = 'paid'),
                    color: AppColors.success),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(allFeesProvider),
              child: feesAsync.when(
                loading: () => const ShimmerListView(),
                error: (e, _) => ErrorStateWidget(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(allFeesProvider),
                ),
                data: (fees) {
                  final filtered = _statusFilter == null
                      ? fees : fees.where((f) => f.status == _statusFilter).toList();

                  if (filtered.isEmpty) {
                    return ListView(children: const [
                      SizedBox(height: 100),
                      EmptyStateWidget(title: 'No fee records found', icon: Icons.payment),
                    ]);
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _FeeCard(fee: filtered[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.isSelected, required this.onTap, this.color});
  final String label; final bool isSelected; final VoidCallback onTap; final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? c : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: AppTextStyles.labelMedium(
          color: isSelected ? AppColors.white : AppColors.textSecondary)),
      ),
    );
  }
}

class _FeeCard extends StatelessWidget {
  const _FeeCard({required this.fee});
  final FeeModel fee;

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (fee.status) {
      case 'paid': statusColor = AppColors.success; break;
      case 'partial': statusColor = AppColors.warning; break;
      default: statusColor = AppColors.error;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0, color: AppColors.surface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.receipt_long, color: AppColors.primary),
        ),
        title: Text('${fee.month}/${fee.year}', style: AppTextStyles.labelLarge()),
        subtitle: Text('Total: Rs ${fee.totalAmount.toInt()} | Paid: Rs ${fee.paidAmount.toInt()}',
            style: AppTextStyles.bodySmall()),
        trailing: StatusBadge(
          label: fee.status.toUpperCase(),
          color: statusColor,
          backgroundColor: statusColor.withOpacity(0.15),
        ),
        onTap: () => context.go('${AppRoutes.wardenFees}/${fee.id}', extra: fee),
      ),
    );
  }
}
