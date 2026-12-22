import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';

import '../../domain/models/product_model.dart';
import '../../../../core/services/menu_repository.dart';
import '../../../../core/widgets/catalog_detail.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/domain/models/cart_model.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});
  @override
  Widget build(BuildContext context) => CatalogDetail<ProductModel>(
    id: CatalogDetail.routeId<ProductModel>((product) => product.id),
    watch: MenuRepository().watchProduct,
    unavailable: 'This item is unavailable.',
    builder: (product) => _ProductForm(product: product),
  );
}

class _ProductForm extends StatefulWidget {
  const _ProductForm({required this.product});
  final ProductModel product;
  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  ProductModel get product => widget.product;
  final Map<String, String> _selectedChoices = {};
  final Set<String> _selectedAddons = {};
  int _quantity = 1;
  final TextEditingController _instructionsController = TextEditingController();
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    // Pre-select first choice for required options
    for (final option in product.options) {
      if (option.required && option.choices.isNotEmpty) {
        _selectedChoices[option.id] = option.choices.first.id;
      }
    }
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  double get _totalPrice {
    double total = product.price * _quantity;
    for (final option in product.options) {
      if (option.type == ProductOptionType.size ||
          option.type == ProductOptionType.variant) {
        final choiceId = _selectedChoices[option.id];
        if (choiceId != null) {
          final choice = option.choices.firstWhereOrNull(
            (c) => c.id == choiceId,
          );
          total += (choice?.priceModifier ?? 0) * _quantity;
        }
      } else if (option.type == ProductOptionType.addon) {
        for (final choice in option.choices) {
          if (_selectedAddons.contains(choice.id)) {
            total += choice.priceModifier * _quantity;
          }
        }
      }
    }
    return total;
  }

  List<SelectedOption> get _buildSelectedOptions {
    final selected = <SelectedOption>[];
    for (final option in product.options) {
      if (option.type == ProductOptionType.size ||
          option.type == ProductOptionType.variant) {
        final choiceId = _selectedChoices[option.id];
        if (choiceId != null) {
          final choice = option.choices.firstWhereOrNull(
            (c) => c.id == choiceId,
          );
          if (choice != null) {
            selected.add(
              SelectedOption(
                optionId: option.id,
                choiceId: choice.id,
                choiceName: choice.name,
                priceModifier: choice.priceModifier,
              ),
            );
          }
        }
      } else if (option.type == ProductOptionType.addon) {
        for (final choice in option.choices) {
          if (_selectedAddons.contains(choice.id)) {
            selected.add(
              SelectedOption(
                optionId: option.id,
                choiceId: choice.id,
                choiceName: choice.name,
                priceModifier: choice.priceModifier,
              ),
            );
          }
        }
      }
    }
    return selected;
  }

  Future<void> _addToCart() async {
    // Validate required options
    for (final option in product.options) {
      if (option.required &&
          (option.type == ProductOptionType.size ||
              option.type == ProductOptionType.variant)) {
        if (!_selectedChoices.containsKey(option.id)) {
          Get.snackbar(
            'Selection Required',
            'Please select ${option.name}',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
      }
    }

    setState(() => _isAdding = true);
    try {
      await Get.find<CartController>().addItem(
        product: product,
        selectedOptions: _buildSelectedOptions,
        quantity: _quantity,
        specialInstructions: _instructionsController.text.trim(),
      );
      Get.back();
      Get.snackbar(
        'Added to Cart! 🛒',
        '${product.name} x$_quantity added successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add item to cart.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildImageAppBar(),
              _buildProductInfo(),
              _buildOptionsSection(),
              _buildSpecialInstructions(),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildImageAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.surface,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.close,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: product.image != null
            ? CachedNetworkImage(
                imageUrl: product.image!,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(
                  color: AppColors.surfaceVariant,
                  child: const Center(
                    child: Text('🍽️', style: TextStyle(fontSize: 80)),
                  ),
                ),
              )
            : Container(
                color: AppColors.surfaceVariant,
                child: const Center(
                  child: Text('🍽️', style: TextStyle(fontSize: 80)),
                ),
              ),
      ),
    );
  }

  Widget _buildProductInfo() {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(product.name, style: AppTextStyles.h2)),
                Text(
                  '₹${product.price.toStringAsFixed(0)}',
                  style: AppTextStyles.priceLarge,
                ),
              ],
            ),
            if (product.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                product.description,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsSection() {
    if (product.options.isEmpty) return const SliverToBoxAdapter();

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, i) {
        final option = product.options[i];
        return _OptionSection(
          option: option,
          selectedChoiceId: _selectedChoices[option.id],
          selectedAddonIds: _selectedAddons,
          onSingleSelect: (choiceId) =>
              setState(() => _selectedChoices[option.id] = choiceId),
          onAddonToggle: (choiceId) {
            setState(() {
              if (_selectedAddons.contains(choiceId)) {
                _selectedAddons.remove(choiceId);
              } else {
                _selectedAddons.add(choiceId);
              }
            });
          },
        );
      }, childCount: product.options.length),
    );
  }

  Widget _buildSpecialInstructions() {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.surface,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.specialInstructions, style: AppTextStyles.h4),
            const SizedBox(height: 12),
            TextField(
              controller: _instructionsController,
              maxLines: 3,
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: AppStrings.specialInstructionsHint,
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).padding.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            QuantityStepper(
              quantity: _quantity,
              onDecrement: () => setState(() => _quantity--),
              onIncrement: () => setState(() => _quantity++),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppButton(
                label: 'Add to Cart  ₹${_totalPrice.toStringAsFixed(0)}',
                onPressed: _addToCart,
                isLoading: _isAdding,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionSection extends StatelessWidget {
  const _OptionSection({
    required this.option,
    required this.selectedChoiceId,
    required this.selectedAddonIds,
    required this.onSingleSelect,
    required this.onAddonToggle,
  });

  final ProductOption option;
  final String? selectedChoiceId;
  final Set<String> selectedAddonIds;
  final void Function(String) onSingleSelect;
  final void Function(String) onAddonToggle;

  @override
  Widget build(BuildContext context) {
    final isAddon = option.type == ProductOptionType.addon;

    return Container(
      color: AppColors.surface,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(option.name, style: AppTextStyles.h4)),
              if (option.required)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    'Required',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...option.choices.map((choice) {
            if (isAddon) {
              return _AddonRow(
                choice: choice,
                isSelected: selectedAddonIds.contains(choice.id),
                onToggle: () => onAddonToggle(choice.id),
              );
            } else {
              return _RadioRow(
                choice: choice,
                isSelected: selectedChoiceId == choice.id,
                onSelect: () => onSingleSelect(choice.id),
              );
            }
          }),
        ],
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.choice,
    required this.isSelected,
    required this.onSelect,
  });

  final ProductOptionChoice choice;
  final bool isSelected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(choice.name, style: AppTextStyles.bodyMedium)),
            if (choice.priceModifier != 0)
              Text(
                choice.priceModifier > 0
                    ? '+₹${choice.priceModifier.toStringAsFixed(0)}'
                    : '₹${choice.priceModifier.toStringAsFixed(0)}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddonRow extends StatelessWidget {
  const _AddonRow({
    required this.choice,
    required this.isSelected,
    required this.onToggle,
  });

  final ProductOptionChoice choice;
  final bool isSelected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(choice.name, style: AppTextStyles.bodyMedium)),
            if (choice.priceModifier != 0)
              Text(
                '+₹${choice.priceModifier.toStringAsFixed(0)}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
