import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/app_error.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../models/room_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';

class AddRoomScreen extends ConsumerStatefulWidget {
  const AddRoomScreen({super.key});

  @override
  ConsumerState<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends ConsumerState<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberController = TextEditingController();
  final _floorController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _type = AppConstants.roomTypeSingle;
  int _capacity = 1;
  final List<String> _selectedAmenities = [];
  bool _isSubmitting = false;

  @override
  void dispose() {
    _roomNumberController.dispose();
    _floorController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    setState(() => _isSubmitting = true);

    final room = RoomModel(
      id: '',
      roomNumber: _roomNumberController.text.trim(),
      floor: int.tryParse(_floorController.text.trim()) ?? 0,
      type: _type,
      capacity: _capacity,
      pricePerMonth: double.tryParse(_priceController.text.trim()) ?? 0,
      status: AppConstants.roomStatusVacant,
      amenities: _selectedAmenities,
      currentOccupants: [],
      description: _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
    );

    final service = ref.read(firestoreServiceProvider);
    final result = await service.createRoom(room);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.fold(
      onSuccess: (_) {
        AppSnackbar.showSuccess(context, 'Room added successfully.');
        context.pop();
      },
      onFailure: (f) => AppSnackbar.showError(context, f.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Room', style: AppTextStyles.h2(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _roomNumberController,
                label: 'Room Number',
                prefixIcon: Icons.meeting_room,
                validator: Validators.required,
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _floorController,
                label: AppStrings.floor,
                prefixIcon: Icons.layers,
                keyboardType: TextInputType.number,
                validator: Validators.required,
              ),
              const SizedBox(height: 16),

              AppDropdownField<String>(
                label: 'Room Type',
                value: _type,
                prefixIcon: Icons.king_bed,
                items: [
                  DropdownMenuItem(value: AppConstants.roomTypeSingle, child: const Text('Single')),
                  DropdownMenuItem(value: AppConstants.roomTypeDouble, child: const Text('Double')),
                  DropdownMenuItem(value: AppConstants.roomTypeTriple, child: const Text('Triple')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _type = val;
                      _capacity = val == 'single' ? 1 : val == 'double' ? 2 : 3;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _priceController,
                label: AppStrings.pricePerMonth,
                prefixIcon: Icons.currency_rupee,
                keyboardType: TextInputType.number,
                validator: Validators.amount,
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _descriptionController,
                label: 'Description (optional)',
                prefixIcon: Icons.description,
                maxLines: 3,
                minLines: 2,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: 20),

              // Amenities
              Text('Amenities', style: AppTextStyles.h4()),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.roomAmenities.map((a) {
                  final selected = _selectedAmenities.contains(a);
                  return FilterChip(
                    label: Text(a),
                    selected: selected,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedAmenities.add(a);
                        } else {
                          _selectedAmenities.remove(a);
                        }
                      });
                    },
                    selectedColor: AppColors.primaryContainer,
                    checkmarkColor: AppColors.primary,
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              AppButton(
                label: 'Add Room',
                onPressed: _isSubmitting ? null : _submit,
                isLoading: _isSubmitting,
                icon: Icons.add,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
