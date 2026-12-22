import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/menu_controller.dart';
import '../../domain/models/product_model.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;

  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _imageUrlController;

  String? _selectedCategoryId;
  bool _isAvailable = true;
  bool _isFeatured = false;
  List<ProductOption> _options = [];

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(
        text: p != null ? p.price.toStringAsFixed(0) : '');
    _imageUrlController = TextEditingController(text: p?.image ?? '');
    _selectedCategoryId = p?.categoryId;
    _isAvailable = p?.isAvailable ?? true;
    _isFeatured = p?.isFeatured ?? false;
    _options = p != null ? List.from(p.options) : [];

    final menuController = Get.find<MenuManagementController>();
    if (_selectedCategoryId == null && menuController.categories.isNotEmpty) {
      _selectedCategoryId = menuController.categories.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final authController = Get.find<AuthController>();
    final menuController = Get.find<MenuManagementController>();
    final businessId = authController.currentBusinessId ?? '';

    final price = double.tryParse(_priceController.text) ?? 0.0;
    final now = DateTime.now();

    final productToSave = ProductModel(
      id: widget.product?.id ?? '',
      businessId: businessId,
      categoryId: _selectedCategoryId ?? '',
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      image: _imageUrlController.text.trim().isNotEmpty
          ? _imageUrlController.text.trim()
          : null,
      price: price,
      isAvailable: _isAvailable,
      isFeatured: _isFeatured,
      options: _options,
      createdAt: widget.product?.createdAt ?? now,
      updatedAt: now,
    );

    menuController.saveProduct(productToSave, isNew: !_isEditing);
  }

  void _addOptionDialog() {
    final optionNameController = TextEditingController();
    ProductOptionType optionType = ProductOptionType.addon;
    bool isRequired = false;
    final List<ProductOptionChoice> choices = [];

    Get.dialog(
      StatefulBuilder(
        builder: (context, setDialogState) {
          final choiceNameController = TextEditingController();
          final choicePriceController = TextEditingController();

          return AlertDialog(
            title: const Text('Add Customization Group'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: optionNameController,
                    decoration: const InputDecoration(
                      labelText: 'Group Name',
                      hintText: 'e.g. Size, Crust, Extra Toppings',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ProductOptionType>(
                    initialValue: optionType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: ProductOptionType.addon,
                        child: Text('Add-on (Multi-select)'),
                      ),
                      DropdownMenuItem(
                        value: ProductOptionType.size,
                        child: Text('Size / Variant (Single select)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => optionType = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Required Selection?'),
                    value: isRequired,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) => setDialogState(() => isRequired = val),
                  ),
                  const Divider(),
                  Text('Choices in this group:', style: AppTextStyles.titleMedium),
                  const SizedBox(height: 8),
                  ...choices.map((c) => ListTile(
                        dense: true,
                        title: Text(c.name),
                        trailing: Text('+₹${c.priceModifier.toStringAsFixed(0)}'),
                      )),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: choiceNameController,
                          decoration: const InputDecoration(
                            hintText: 'Choice Name (e.g. Extra Cheese)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: choicePriceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Price (₹)',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: AppColors.primary),
                        onPressed: () {
                          if (choiceNameController.text.trim().isNotEmpty) {
                            setDialogState(() {
                              choices.add(ProductOptionChoice(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                name: choiceNameController.text.trim(),
                                priceModifier: double.tryParse(choicePriceController.text) ?? 0.0,
                              ));
                              choiceNameController.clear();
                              choicePriceController.clear();
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (optionNameController.text.trim().isNotEmpty && choices.isNotEmpty) {
                    setState(() {
                      _options.add(ProductOption(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: optionNameController.text.trim(),
                        type: optionType,
                        required: isRequired,
                        choices: choices,
                      ));
                    });
                    Get.back();
                  }
                },
                child: const Text('Save Group'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuController = Get.find<MenuManagementController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Dish' : 'Add New Dish'),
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
                label: 'Dish / Item Name',
                hint: 'e.g. Paneer Butter Masala',
                prefixIcon: Icons.restaurant_menu_rounded,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Dish name is required' : null,
              ),
              const SizedBox(height: 16),

              Text('Category', style: AppTextStyles.labelMedium),
              const SizedBox(height: 6),
              Obx(() {
                final cats = menuController.categories;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategoryId,
                      isExpanded: true,
                      hint: const Text('Select Category'),
                      items: cats.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat.id,
                          child: Text(cat.name, style: AppTextStyles.bodyLarge),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCategoryId = val;
                        });
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              AppTextField(
                controller: _priceController,
                label: 'Base Price (₹)',
                hint: '199',
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Price is required';
                  }
                  if (double.tryParse(val) == null) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _descController,
                label: 'Description',
                hint: 'Describe ingredients, taste, or portion size...',
                maxLines: 3,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _imageUrlController,
                label: 'Image URL (Optional)',
                hint: 'https://images.unsplash.com/...',
                prefixIcon: Icons.image_outlined,
              ),
              const SizedBox(height: 16),

              // Switches
              SwitchListTile(
                title: Text('In Stock / Available', style: AppTextStyles.titleMedium),
                subtitle: Text('Customers can order this dish immediately',
                    style: AppTextStyles.bodySmall),
                value: _isAvailable,
                activeThumbColor: AppColors.orderCompleted,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _isAvailable = val),
              ),

              SwitchListTile(
                title: Text('Featured Dish', style: AppTextStyles.titleMedium),
                subtitle: Text('Showcase on top of the customer menu',
                    style: AppTextStyles.bodySmall),
                value: _isFeatured,
                activeThumbColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _isFeatured = val),
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              // Options / Addons Builder
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Customizations & Addons', style: AppTextStyles.titleLarge),
                  TextButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Group'),
                    onPressed: _addOptionDialog,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (_options.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'No customization options added yet (e.g., Sizes, Toppings, Spice Level).',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._options.map((opt) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(opt.name, style: AppTextStyles.titleMedium),
                            Text(
                              '${opt.choices.length} choices • ${opt.type.value}',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.error, size: 20),
                          onPressed: () {
                            setState(() {
                              _options.remove(opt);
                            });
                          },
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 32),
              Obx(() => AppButton(
                    text: _isEditing ? 'Update Dish' : 'Save Dish to Menu',
                    isLoading: menuController.isLoading.value,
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
