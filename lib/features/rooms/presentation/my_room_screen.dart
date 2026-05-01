import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/room_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/empty_state.dart';

/// Provider that fetches the current student's assigned room.
final myRoomProvider = FutureProvider.autoDispose<RoomModel?>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.roomId == null || user.roomId!.isEmpty) return null;

  final firestoreService = ref.watch(firestoreServiceProvider);
  final result = await firestoreService.getRoom(user.roomId!);
  return result.fold(
    onSuccess: (room) => room,
    onFailure: (_) => null,
  );
});

class MyRoomScreen extends ConsumerWidget {
  const MyRoomScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomAsync = ref.watch(myRoomProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.myRoom,
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: roomAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(myRoomProvider),
        ),
        data: (room) {
          if (room == null) {
            return const EmptyStateWidget(
              title: 'No Room Assigned',
              subtitle:
                  'You haven\'t been assigned a room yet. Browse available rooms to submit a booking request.',
              icon: Icons.meeting_room_outlined,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Room header card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.bed_rounded,
                            size: 40, color: AppColors.white),
                      ),
                      const SizedBox(height: 16),
                      Text('Room ${room.roomNumber}',
                          style: AppTextStyles.h1(color: AppColors.white)),
                      const SizedBox(height: 4),
                      Text(
                          'Floor ${room.floor} | ${room.type[0].toUpperCase()}${room.type.substring(1)}',
                          style:
                              AppTextStyles.bodyMedium(color: Colors.white70)),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Details
                _Card(
                  title: 'Room Information',
                  children: [
                    _Row(
                        icon: Icons.people,
                        label: 'Capacity',
                        value: '${room.capacity}'),
                    _Row(
                        icon: Icons.person,
                        label: 'Current Occupants',
                        value: '${room.currentOccupants.length}'),
                    _Row(
                        icon: Icons.attach_money,
                        label: 'Price / Month',
                        value: 'Rs ${room.pricePerMonth.toInt()}'),
                  ],
                ),

                const SizedBox(height: 16),

                // Amenities
                if (room.amenities.isNotEmpty)
                  _Card(
                    title: 'Amenities',
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: room.amenities
                            .map((a) => Chip(
                                  label: Text(a,
                                      style: AppTextStyles.bodySmall()),
                                  backgroundColor: AppColors.primaryContainer,
                                  side: BorderSide.none,
                                ))
                            .toList(),
                      ),
                    ],
                  ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});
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
          ...children,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(label, style: AppTextStyles.bodyMedium()),
          const Spacer(),
          Text(value, style: AppTextStyles.labelLarge()),
        ],
      ),
    );
  }
}
