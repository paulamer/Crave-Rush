import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../auth/domain/user_model.dart';

class AddressFormSheet extends StatefulWidget {
  final AddressModel? existing;
  final ValueChanged<AddressModel> onSaved;

  const AddressFormSheet({
    super.key,
    this.existing,
    required this.onSaved,
  });

  @override
  State<AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _labelController;
  late TextEditingController _streetController;
  late TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    _labelController =
        TextEditingController(text: widget.existing?.label ?? '');
    _streetController =
        TextEditingController(text: widget.existing?.street ?? '');
    _cityController =
        TextEditingController(text: widget.existing?.city ?? '');
  }

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final address = AddressModel(
      id: widget.existing?.id ?? const Uuid().v4(),
      label: _labelController.text.trim(),
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
    );
    widget.onSaved(address);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                widget.existing == null
                    ? AppStrings.addNewAddress
                    : 'Edit Address',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _labelController,
                validator: (v) => Validators.required(v),
                decoration: const InputDecoration(
                  labelText: AppStrings.addressLabel,
                  prefixIcon: Icon(Icons.label_outline_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _streetController,
                validator: (v) => Validators.required(v),
                decoration: const InputDecoration(
                  labelText: AppStrings.streetAddress,
                  prefixIcon: Icon(Icons.edit_road_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cityController,
                validator: (v) => Validators.required(v),
                decoration: const InputDecoration(
                  labelText: AppStrings.city,
                  prefixIcon: Icon(Icons.location_city_rounded),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: AppStrings.saveAddress,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

