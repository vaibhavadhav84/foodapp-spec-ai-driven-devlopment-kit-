import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../business/domain/models/business_model.dart';
import '../../../business/presentation/controllers/business_controller.dart';

class EditBusinessProfileScreen extends StatefulWidget {
  const EditBusinessProfileScreen({super.key});

  @override
  State<EditBusinessProfileScreen> createState() =>
      _EditBusinessProfileScreenState();
}

class _EditBusinessProfileScreenState extends State<EditBusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _phoneController;
  late TextEditingController _streetController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pincodeController;
  late TextEditingController _openingTimeController;
  late TextEditingController _closingTimeController;

  @override
  void initState() {
    super.initState();
    final business = Get.find<BusinessController>().currentBusiness.value;
    _nameController = TextEditingController(text: business?.name ?? '');
    _descController = TextEditingController(text: business?.description ?? '');
    _phoneController = TextEditingController(text: business?.phone ?? '');
    _streetController =
        TextEditingController(text: business?.address.street ?? '');
    _cityController = TextEditingController(text: business?.address.city ?? '');
    _stateController =
        TextEditingController(text: business?.address.state ?? '');
    _pincodeController =
        TextEditingController(text: business?.address.pincode ?? '');
    _openingTimeController =
        TextEditingController(text: business?.openingTime ?? '09:00');
    _closingTimeController =
        TextEditingController(text: business?.closingTime ?? '22:00');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = Get.find<BusinessController>();
    controller.updateBusinessProfile(
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      phone: _phoneController.text.trim(),
      address: BusinessAddress(
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
      ),
      openingTime: _openingTimeController.text.trim(),
      closingTime: _closingTimeController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BusinessController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Store Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Business / Restaurant Name',
                hint: 'Spice Garden',
                prefixIcon: Icons.store_rounded,
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Store name is required'
                    : null,
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _descController,
                label: 'Short Tagline / Description',
                hint: 'Authentic Indian curries and quick lunch sets',
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _phoneController,
                label: 'Contact Phone Number',
                hint: '+91 98765 43210',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),

              Text('Kitchen Timings', style: AppTextStyles.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _openingTimeController,
                      label: 'Opening Time',
                      hint: '09:00',
                      prefixIcon: Icons.schedule_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _closingTimeController,
                      label: 'Closing Time',
                      hint: '22:00',
                      prefixIcon: Icons.schedule_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text('Store Address', style: AppTextStyles.titleMedium),
              const SizedBox(height: 12),
              AppTextField(
                controller: _streetController,
                label: 'Street / Building / Landmark',
                hint: 'Shop 4, Ground Floor, Tech Park',
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _cityController,
                      label: 'City',
                      hint: 'Pune',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _pincodeController,
                      label: 'Pincode',
                      hint: '411057',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              Obx(() => AppButton(
                    text: 'Save Changes',
                    isLoading: controller.isLoading.value,
                    onPressed: _save,
                  )),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
