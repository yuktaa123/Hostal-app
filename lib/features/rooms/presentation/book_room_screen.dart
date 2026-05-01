import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/room_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import 'providers/rooms_provider.dart';

class BookRoomScreen extends ConsumerStatefulWidget {
  const BookRoomScreen({super.key, required this.room});
  final RoomModel room;

  @override
  ConsumerState<BookRoomScreen> createState() => _BookRoomScreenState();
}

class _BookRoomScreenState extends ConsumerState<BookRoomScreen> {
  DateTime? _checkInDate;
  DateTime? _checkOutDate;

  Future<void> _submit() async {
    if (_checkInDate == null || _checkOutDate == null) {
      AppSnackbar.showError(
          context, 'Please select both check-in and check-out dates.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userModel = ref.read(currentUserProvider).valueOrNull;

    final success = await ref.read(bookRoomProvider.notifier).bookRoom(
          studentId: user.uid,
          roomId: widget.room.id,
          roomNumber: widget.room.roomNumber,
          studentName: userModel?.name ?? '',
          checkInDate: _checkInDate!,
          checkOutDate: _checkOutDate!,
        );

    if (!mounted) return;
    if (success) {
      AppSnackbar.showSuccess(
          context, 'Booking request submitted. Awaiting warden approval.');
      context.pop();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookRoomProvider);
    final isLoading = bookingState.isLoading;

    ref.listen<AsyncValue<void>>(bookRoomProvider, (prev, next) {
      if (prev?.isLoading == true) {
        next.whenOrNull(
          error: (error, _) {
            final msg =
                error is AppFailure ? error.message : AppStrings.errorGeneric;
            AppSnackbar.showError(context, msg);
          },
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.bookRoom,
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Room summary card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.bed_rounded,
                        color: AppColors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Room ${widget.room.roomNumber}',
                            style:
                                AppTextStyles.h3(color: AppColors.white)),
                        Text(
                            'Floor ${widget.room.floor} | ${widget.room.type}',
                            style: AppTextStyles.bodySmall(
                                color: Colors.white70)),
                      ],
                    ),
                  ),
                  Text(
                    'Rs ${widget.room.pricePerMonth.toInt()}/mo',
                    style: AppTextStyles.labelLarge(color: AppColors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Check-in date
            AppDateField(
              label: 'Check-in Date',
              value: _checkInDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateSelected: (date) {
                setState(() {
                  _checkInDate = date;
                  if (_checkOutDate != null &&
                      _checkOutDate!.isBefore(date)) {
                    _checkOutDate = null;
                  }
                });
              },
            ),

            const SizedBox(height: 20),

            // Check-out date
            AppDateField(
              label: 'Check-out Date',
              value: _checkOutDate,
              firstDate: _checkInDate ?? DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateSelected: (date) =>
                  setState(() => _checkOutDate = date),
            ),

            const SizedBox(height: 24),

            // Info banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.infoContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.info, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your booking request will be reviewed by the warden. You will be notified once approved.',
                      style: AppTextStyles.bodySmall(color: AppColors.info),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            AppButton(
              label: AppStrings.confirm,
              onPressed: isLoading ? null : _submit,
              isLoading: isLoading,
              icon: Icons.check_circle,
            ),
          ],
        ),
      ),
    );
  }
}
