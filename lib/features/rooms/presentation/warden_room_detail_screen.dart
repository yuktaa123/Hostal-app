import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/room_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';

class WardenRoomDetailScreen extends ConsumerWidget {
  const WardenRoomDetailScreen({super.key, required this.room});
  final RoomModel room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor;
    switch (room.status) {
      case 'vacant': statusColor = AppColors.roomVacant; break;
      case 'occupied': statusColor = AppColors.roomOccupied; break;
      default: statusColor = AppColors.roomMaintenance;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${room.roomNumber}',
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.bed_rounded, size: 40, color: AppColors.white),
                  ),
                  const SizedBox(height: 16),
                  Text('Room ${room.roomNumber}', style: AppTextStyles.h1(color: AppColors.white)),
                  const SizedBox(height: 8),
                  StatusBadge(label: room.status.toUpperCase(), color: AppColors.white, backgroundColor: statusColor),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Card(title: 'Room Info', children: [
                    _Row(label: 'Floor', value: '${room.floor}'),
                    _Row(label: 'Type', value: room.type),
                    _Row(label: 'Capacity', value: '${room.capacity}'),
                    _Row(label: 'Occupants', value: '${room.currentOccupants.length}'),
                    _Row(label: 'Price/Month', value: 'Rs ${room.pricePerMonth.toInt()}'),
                  ]),

                  if (room.amenities.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _Card(title: 'Amenities', children: [
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: room.amenities.map((a) => Chip(
                          label: Text(a, style: AppTextStyles.bodySmall()),
                          backgroundColor: AppColors.primaryContainer,
                          side: BorderSide.none,
                        )).toList(),
                      ),
                    ]),
                  ],

                  const SizedBox(height: 24),

                  // Status actions
                  Text('Change Status', style: AppTextStyles.h4()),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _StatusButton(
                        label: 'Vacant', color: AppColors.roomVacant,
                        isSelected: room.status == 'vacant',
                        onTap: () => _changeStatus(context, ref, 'vacant'),
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: _StatusButton(
                        label: 'Occupied', color: AppColors.roomOccupied,
                        isSelected: room.status == 'occupied',
                        onTap: () => _changeStatus(context, ref, 'occupied'),
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: _StatusButton(
                        label: 'Maint.', color: AppColors.roomMaintenance,
                        isSelected: room.status == 'maintenance',
                        onTap: () => _changeStatus(context, ref, 'maintenance'),
                      )),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, WidgetRef ref, String status) async {
    final service = ref.read(firestoreServiceProvider);
    final result = await service.updateRoomStatus(room.id, status);
    result.fold(
      onSuccess: (_) {
        AppSnackbar.showSuccess(context, 'Room status updated to $status');
        context.pop();
      },
      onFailure: (f) => AppSnackbar.showError(context, f.message),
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
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTextStyles.h4()),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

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

class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.label, required this.color, required this.isSelected, required this.onTap});
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: isSelected ? 2 : 1),
        ),
        child: Center(child: Text(label, style: AppTextStyles.labelMedium(
          color: isSelected ? AppColors.white : color))),
      ),
    );
  }
}
