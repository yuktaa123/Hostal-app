import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/room_model.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/rooms_provider.dart';

class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(roomsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.availableRooms,
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: _statusFilter == null,
                  onTap: () => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Vacant',
                  isSelected: _statusFilter == AppConstants.roomStatusVacant,
                  onTap: () => setState(
                      () => _statusFilter = AppConstants.roomStatusVacant),
                  color: AppColors.roomVacant,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Occupied',
                  isSelected: _statusFilter == AppConstants.roomStatusOccupied,
                  onTap: () => setState(
                      () => _statusFilter = AppConstants.roomStatusOccupied),
                  color: AppColors.roomOccupied,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Maintenance',
                  isSelected:
                      _statusFilter == AppConstants.roomStatusMaintenance,
                  onTap: () => setState(
                      () => _statusFilter = AppConstants.roomStatusMaintenance),
                  color: AppColors.roomMaintenance,
                ),
              ],
            ),
          ),

          // Rooms grid
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(roomsStreamProvider),
              child: roomsAsync.when(
                loading: () => const ShimmerGrid(),
                error: (e, _) => ErrorStateWidget(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(roomsStreamProvider),
                ),
                data: (rooms) {
                  final filtered = _statusFilter == null
                      ? rooms
                      : rooms
                          .where((r) => r.status == _statusFilter)
                          .toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 100),
                        EmptyStateWidget(
                          title: AppStrings.emptyRooms,
                          icon: Icons.meeting_room_outlined,
                        ),
                      ],
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _RoomCard(room: filtered[i]),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium(
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});
  final RoomModel room;

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (room.status) {
      case 'vacant':
        statusColor = AppColors.roomVacant;
        break;
      case 'occupied':
        statusColor = AppColors.roomOccupied;
        break;
      default:
        statusColor = AppColors.roomMaintenance;
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: AppColors.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(
          '${AppRoutes.studentRooms}/${room.id}',
          extra: room,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Room icon + status
              Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Icon(Icons.bed_rounded,
                          size: 40, color: AppColors.primary),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text('Room ${room.roomNumber}', style: AppTextStyles.h4()),
              const SizedBox(height: 4),
              Text('Floor ${room.floor} | ${room.type}',
                  style: AppTextStyles.bodySmall()),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rs ${room.pricePerMonth.toInt()}/mo',
                    style: AppTextStyles.labelMedium(color: AppColors.primary),
                  ),
                  Text(
                    '${room.availableSlots}/${room.capacity}',
                    style: AppTextStyles.caption(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
