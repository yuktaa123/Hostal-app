import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/room_model.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/shimmer_loading.dart';
import 'providers/rooms_provider.dart';

class WardenRoomsScreen extends ConsumerStatefulWidget {
  const WardenRoomsScreen({super.key});

  @override
  ConsumerState<WardenRoomsScreen> createState() => _WardenRoomsScreenState();
}

class _WardenRoomsScreenState extends ConsumerState<WardenRoomsScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(roomsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.roomManagement,
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(AppRoutes.wardenAddRoom),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Room'),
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
                _Chip(label: 'Vacant', isSelected: _statusFilter == 'vacant',
                    onTap: () => setState(() => _statusFilter = 'vacant'),
                    color: AppColors.roomVacant),
                const SizedBox(width: 8),
                _Chip(label: 'Occupied', isSelected: _statusFilter == 'occupied',
                    onTap: () => setState(() => _statusFilter = 'occupied'),
                    color: AppColors.roomOccupied),
                const SizedBox(width: 8),
                _Chip(label: 'Maintenance', isSelected: _statusFilter == 'maintenance',
                    onTap: () => setState(() => _statusFilter = 'maintenance'),
                    color: AppColors.roomMaintenance),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(roomsStreamProvider),
              child: roomsAsync.when(
                loading: () => const ShimmerListView(),
                error: (e, _) => ErrorStateWidget(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(roomsStreamProvider),
                ),
                data: (rooms) {
                  final filtered = _statusFilter == null
                      ? rooms
                      : rooms.where((r) => r.status == _statusFilter).toList();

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

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.isSelected, required this.onTap, this.color});
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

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

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});
  final RoomModel room;

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (room.status) {
      case 'vacant': statusColor = AppColors.roomVacant; break;
      case 'occupied': statusColor = AppColors.roomOccupied; break;
      default: statusColor = AppColors.roomMaintenance;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.surface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bed_rounded, color: AppColors.primary),
        ),
        title: Text('Room ${room.roomNumber}', style: AppTextStyles.labelLarge()),
        subtitle: Text('Floor ${room.floor} | ${room.type} | ${room.currentOccupants.length}/${room.capacity}',
            style: AppTextStyles.bodySmall()),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusBadge(label: room.status, color: statusColor,
                backgroundColor: statusColor.withOpacity(0.15)),
            const SizedBox(height: 4),
            Text('Rs ${room.pricePerMonth.toInt()}/mo', style: AppTextStyles.caption()),
          ],
        ),
        onTap: () => context.go('${AppRoutes.wardenRooms}/${room.id}', extra: room),
      ),
    );
  }
}
