import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/fee_model.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import 'providers/fees_provider.dart';

class FeeDetailScreen extends ConsumerStatefulWidget {
  const FeeDetailScreen({super.key, required this.fee});

  /// The fee passed from the list screen. The screen also watches the stream
  /// so it reflects live Firestore updates (e.g. after a payment).
  final FeeModel fee;

  @override
  ConsumerState<FeeDetailScreen> createState() => _FeeDetailScreenState();
}

class _FeeDetailScreenState extends ConsumerState<FeeDetailScreen> {
  late Razorpay _razorpay;
  bool _isProcessing = false;

  // Key is injected at compile time via --dart-define=RAZORPAY_KEY=rzp_test_...
  // Never hardcode keys in source. Run with:
  //   flutter run --dart-define=RAZORPAY_KEY=rzp_test_XXXXXXXXXXXXXXXX
  static const String _razorpayKey =
      String.fromEnvironment('RAZORPAY_KEY', defaultValue: '');

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  // ─── Razorpay helpers ────────────────────────────────────────────────────

  /// Returns the live fee from the stream if available, falls back to the
  /// fee passed via constructor (handles navigation before stream emits).
  FeeModel get _liveFee {
    final fees = ref.read(feesStreamProvider).valueOrNull;
    return fees?.firstWhere(
          (f) => f.id == widget.fee.id,
          orElse: () => widget.fee,
        ) ??
        widget.fee;
  }

  void _openRazorpay() {
    // Duplicate-tap / re-entry guard — the button is disabled via isLoading
    // in build(), but this is a hard safety net in case the callback fires
    // before the next frame (e.g. fast double-tap on slow devices).
    if (_isProcessing) return;

    // Fail fast if the key was not injected at compile time.
    if (_razorpayKey.isEmpty) {
      AppSnackbar.showError(
        context,
        'Payment gateway is not configured. Contact the administrator.',
      );
      return;
    }

    final fee = _liveFee;

    if (fee.isPaid) {
      AppSnackbar.showInfo(context, 'This fee is already fully paid.');
      return;
    }

    final dueInPaise = (fee.dueAmount * 100).toInt();
    if (dueInPaise <= 0) {
      AppSnackbar.showInfo(context, 'No outstanding amount to pay.');
      return;
    }

    final options = <String, dynamic>{
      'key': _razorpayKey,
      'amount': dueInPaise,
      'name': 'HostelEase',
      'description': 'Fee — ${_monthName(fee.month)} ${fee.year}',
      'prefill': {
        'contact': '',
        'email': '',
      },
      'theme': {'color': '#1565C0'},
    };

    try {
      setState(() => _isProcessing = true);
      _razorpay.open(options);
    } catch (e) {
      setState(() => _isProcessing = false);
      AppSnackbar.showError(context, 'Failed to open payment gateway. Please try again.');
    }
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    final paymentId = response.paymentId ?? '';
    final fee = _liveFee;

    final success = await ref.read(feesNotifierProvider.notifier).payFee(
          feeId: fee.id,
          amount: fee.dueAmount,
          transactionId: paymentId,
        );

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (success) {
      AppSnackbar.showSuccess(context, 'Payment of ₹${fee.dueAmount.toStringAsFixed(0)} recorded successfully!');
    } else {
      final err = ref.read(feesNotifierProvider).error;
      AppSnackbar.showError(
        context,
        err?.toString() ?? 'Payment succeeded on gateway but update failed. Contact support with ID: $paymentId',
      );
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _isProcessing = false);
    final msg = response.message?.isNotEmpty == true
        ? response.message!
        : 'Payment failed. Please try again.';
    AppSnackbar.showError(context, msg);
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    setState(() => _isProcessing = false);
    AppSnackbar.showInfo(
      context,
      'External wallet selected: ${response.walletName ?? 'Unknown'}.',
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Watch the stream so the UI updates in real-time after a successful payment.
    final feesAsync = ref.watch(feesStreamProvider);
    final fee = feesAsync.maybeWhen(
      data: (fees) =>
          fees.firstWhere((f) => f.id == widget.fee.id, orElse: () => widget.fee),
      orElse: () => widget.fee,
    );

    final paymentState = ref.watch(feesNotifierProvider);
    final isLoading = paymentState.isLoading || _isProcessing;

    final currency =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_monthName(fee.month)} ${fee.year}',
                    style: AppTextStyles.h3(color: Colors.white),
                  ),
                  Text(
                    'Fee Details',
                    style: AppTextStyles.bodySmall(color: Colors.white70),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Summary Card ──────────────────────────────
                _SummaryCard(fee: fee, currency: currency),
                const SizedBox(height: 16),

                // ── Breakdown Card ────────────────────────────
                _BreakdownCard(fee: fee, currency: currency),
                const SizedBox(height: 16),

                // ── Payment History ───────────────────────────
                if (fee.paymentHistory.isNotEmpty) ...[
                  _PaymentHistoryCard(
                      history: fee.paymentHistory, currency: currency),
                  const SizedBox(height: 16),
                ],

                // ── Pay Now Button ────────────────────────────
                if (!fee.isPaid)
                  AppButton(
                    label: isLoading
                        ? 'Processing…'
                        : 'Pay Now  ${currency.format(fee.dueAmount)}',
                    onPressed: isLoading ? null : _openRazorpay,
                    isLoading: isLoading,
                    icon: Icons.payment_rounded,
                  ),

                if (fee.isPaid)
                  _PaidBanner(),

                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  static String _monthName(int month) {
    const names = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[month.clamp(1, 12)];
  }
}

// ─── Summary Card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.fee, required this.currency});

  final FeeModel fee;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final (badgeColor, badgeBg, badgeLabel) = _statusStyle(fee.status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: AppTextStyles.bodyMedium(color: Colors.white70)),
              StatusBadge(
                label: badgeLabel,
                color: badgeColor,
                backgroundColor: badgeBg,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              currency.format(fee.totalAmount),
              style: AppTextStyles.amount(color: Colors.white, fontSize: 32),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _SummaryTile(
                label: 'Paid',
                value: currency.format(fee.paidAmount),
                color: Colors.greenAccent.shade200,
              ),
              _SummaryTile(
                label: 'Due',
                value: currency.format(fee.dueAmount),
                color: fee.dueAmount > 0
                    ? Colors.redAccent.shade100
                    : Colors.greenAccent.shade200,
              ),
              _SummaryTile(
                label: 'Due Date',
                value: DateFormat('dd MMM').format(fee.dueDate),
                color: fee.isOverdue ? Colors.redAccent.shade100 : Colors.white70,
              ),
            ],
          ),
        ],
      ),
    );
  }

  (Color, Color, String) _statusStyle(String status) {
    switch (status) {
      case 'paid':
        return (AppColors.success, AppColors.successContainer, 'Paid');
      case 'partial':
        return (AppColors.warning, AppColors.warningContainer, 'Partial');
      default:
        return (AppColors.error, AppColors.errorContainer, 'Unpaid');
    }
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: AppTextStyles.caption(color: Colors.white60)),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.labelLarge(color: color)),
        ],
      ),
    );
  }
}

// ─── Breakdown Card ───────────────────────────────────────────────────────────

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.fee, required this.currency});

  final FeeModel fee;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fee Breakdown', style: AppTextStyles.h4()),
          const SizedBox(height: 16),
          _BreakdownRow(
            icon: Icons.bed_outlined,
            label: 'Rent',
            amount: currency.format(fee.rentAmount),
            color: AppColors.primary,
          ),
          const _Divider(),
          _BreakdownRow(
            icon: Icons.restaurant_outlined,
            label: 'Mess',
            amount: currency.format(fee.messAmount),
            color: AppColors.secondary,
          ),
          const _Divider(),
          _BreakdownRow(
            icon: Icons.bolt_outlined,
            label: 'Electricity',
            amount: currency.format(fee.electricityAmount),
            color: AppColors.warning,
          ),
          if (fee.maintenanceAmount > 0) ...[
            const _Divider(),
            _BreakdownRow(
              icon: Icons.build_outlined,
              label: 'Maintenance',
              amount: currency.format(fee.maintenanceAmount),
              color: AppColors.error,
            ),
          ],
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: AppColors.divider,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTextStyles.labelLarge()),
              Text(
                currency.format(fee.totalAmount),
                style: AppTextStyles.labelLarge(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium())),
          Text(amount, style: AppTextStyles.labelLarge()),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.divider, indent: 48);
  }
}

// ─── Payment History Card ─────────────────────────────────────────────────────

class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard({required this.history, required this.currency});

  final List<PaymentRecord> history;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment History', style: AppTextStyles.h4()),
          const SizedBox(height: 12),
          ...history.reversed.map(
            (record) => _PaymentHistoryTile(record: record, currency: currency),
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({required this.record, required this.currency});

  final PaymentRecord record;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currency.format(record.amount),
                  style: AppTextStyles.labelLarge(color: AppColors.success),
                ),
                Text(
                  '${_capitalize(record.method)} · ${DateFormat('dd MMM yyyy, hh:mm a').format(record.paidAt)}',
                  style: AppTextStyles.bodySmall(),
                ),
                if (record.transactionId != null)
                  Text(
                    'ID: ${record.transactionId}',
                    style: AppTextStyles.caption(),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

// ─── Paid Banner ──────────────────────────────────────────────────────────────

class _PaidBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.successContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.verified_rounded,
              color: AppColors.success, size: 24),
          const SizedBox(width: 10),
          Text(
            'This fee has been fully paid',
            style: AppTextStyles.labelLarge(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}
