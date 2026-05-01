import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/fee_model.dart';
import '../../../widgets/custom_button.dart';

class WardenFeeDetailScreen extends ConsumerWidget {
  const WardenFeeDetailScreen({super.key, required this.fee});
  final FeeModel fee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor;
    switch (fee.status) {
      case 'paid': statusColor = AppColors.success; break;
      case 'partial': statusColor = AppColors.warning; break;
      default: statusColor = AppColors.error;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Fee Details', style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Summary card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text('${fee.month}/${fee.year}', style: AppTextStyles.h2(color: AppColors.white)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _AmountCol(label: 'Total', amount: fee.totalAmount),
                      _AmountCol(label: 'Paid', amount: fee.paidAmount),
                      _AmountCol(label: 'Due', amount: fee.totalAmount - fee.paidAmount),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StatusBadge(label: fee.status.toUpperCase(), color: AppColors.white, backgroundColor: statusColor),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Breakdown
            _Card(title: AppStrings.feeBreakdown, children: [
              _Row(label: AppStrings.rent, value: 'Rs ${fee.rentAmount.toInt()}'),
              _Row(label: AppStrings.mess, value: 'Rs ${fee.messAmount.toInt()}'),
              _Row(label: AppStrings.electricity, value: 'Rs ${fee.electricityAmount.toInt()}'),
              if (fee.maintenanceAmount > 0)
                _Row(label: AppStrings.maintenance, value: 'Rs ${fee.maintenanceAmount.toInt()}'),
              const Divider(),
              _Row(label: AppStrings.totalAmount, value: 'Rs ${fee.totalAmount.toInt()}'),
            ]),

            const SizedBox(height: 16),

            // Payment history
            if (fee.paymentHistory.isNotEmpty)
              _Card(title: AppStrings.paymentHistory, children: [
                ...fee.paymentHistory.reversed.map((p) {
                  final date = DateFormat('dd MMM yyyy').format(p.paidAt);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Rs ${p.amount.toInt()}', style: AppTextStyles.labelLarge()),
                          Text(date, style: AppTextStyles.caption()),
                        ]),
                        Text(p.method, style: AppTextStyles.bodySmall()),
                      ],
                    ),
                  );
                }),
              ]),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _AmountCol extends StatelessWidget {
  const _AmountCol({required this.label, required this.amount});
  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text('Rs ${amount.toInt()}', style: AppTextStyles.h3(color: AppColors.white)),
      Text(label, style: AppTextStyles.bodySmall(color: Colors.white70)),
    ]);
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});
  final String title; final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTextStyles.h4()), const SizedBox(height: 12), ...children,
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label; final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTextStyles.bodyMedium()),
        Text(value, style: AppTextStyles.labelLarge()),
      ]),
    );
  }
}
