import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../models/room_model.dart';
import '../../../widgets/custom_button.dart';

class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({super.key, required this.room});
  final RoomModel room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor;
    String statusText;
    switch (room.status) {
      case 'vacant':
        statusColor = AppColors.roomVacant;
        statusText = 'Vacant';
        break;
      case 'occupied':
        statusColor = AppColors.roomOccupied;
        statusText = 'Occupied';
        break;
      default:
        statusColor = AppColors.roomMaintenance;
        statusText = 'Under Maintenance';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${room.roomNumber}',
            style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      bottomNavigationBar: room.isVacant && room.availableSlots > 0
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: AppButton(
                label: AppStrings.bookRoom,
                onPressed: () => context.go(
                  '${AppRoutes.studentRooms}/${room.id}/book',
                  extra: room,
                ),
                icon: Icons.bookmark_add,
              ),
            )
          : null,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.bed_rounded,
                        size: 44, color: AppColors.white),
                  ),
                  const SizedBox(height: 16),
                  Text('Room ${room.roomNumber}',
                      style: AppTextStyles.h1(color: AppColors.white)),
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: statusText,
                    color: AppColors.white,
                    backgroundColor: statusColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Rs ${room.pricePerMonth.toInt()} / month',
                    style: AppTextStyles.amount(color: AppColors.white),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Room details
                  _DetailCard(
                    title: AppStrings.roomDetails,
                    children: [
                      _DetailRow(
                          icon: Icons.layers,
                          label: AppStrings.floor,
                          value: '${room.floor}'),
                      _DetailRow(
                          icon: Icons.king_bed,
                          label: 'Type',
                          value: room.type[0].toUpperCase() +
                              room.type.substring(1)),
                      _DetailRow(
                          icon: Icons.people,
                          label: AppStrings.capacity,
                          value: '${room.capacity} person(s)'),
                      _DetailRow(
                          icon: Icons.event_available,
                          label: 'Available Slots',
                          value: '${room.availableSlots}'),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Amenities
                  if (room.amenities.isNotEmpty)
                    _DetailCard(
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
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ))
                              .toList(),
                        ),
                      ],
                    ),

                  if (room.description != null &&
                      room.description!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailCard(
                      title: 'Description',
                      children: [
                        Text(room.description!,
                            style: AppTextStyles.bodyMedium()),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.children});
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
