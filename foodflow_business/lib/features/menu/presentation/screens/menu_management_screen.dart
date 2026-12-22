import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../controllers/menu_controller.dart';
import '../../domain/models/product_model.dart';
import 'add_edit_product_screen.dart';

class MenuManagementScreen extends StatelessWidget {
  const MenuManagementScreen({super.key});

  void _showAddCategoryDialog(
      BuildContext context, MenuManagementController controller) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Add Menu Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g. Beverages, Starters, Desserts',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Short description',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                Get.back();
                controller.addCategory(
                  nameController.text.trim(),
                  descController.text.trim(),
                );
              }
            },
            child: const Text('Add Category'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MenuManagementController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu & Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: 'Add Category',
            onPressed: () => _showAddCategoryDialog(context, controller),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Dish',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => Get.to(() => const AddEditProductScreen()),
      ),
      body: Column(
        children: [
          // Category chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Obx(() {
              final categories = controller.categories;
              final selectedCat = controller.selectedCategoryId.value;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('All Items (${controller.products.length})'),
                        selected: selectedCat == 'all',
                        onSelected: (_) =>
                            controller.selectedCategoryId.value = 'all',
                        selectedColor: AppColors.primary,
                        labelStyle: AppTextStyles.labelMedium.copyWith(
                          color: selectedCat == 'all'
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight: selectedCat == 'all'
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                        backgroundColor: AppColors.surfaceVariant,
                        showCheckmark: false,
                      ),
                    ),
                    ...categories.map((cat) {
                      final isSelected = selectedCat == cat.id;
                      final count = controller.products
                          .where((p) => p.categoryId == cat.id)
                          .length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${cat.name} ($count)'),
                          selected: isSelected,
                          onSelected: (_) =>
                              controller.selectedCategoryId.value = cat.id,
                          selectedColor: AppColors.primary,
                          labelStyle: AppTextStyles.labelMedium.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                          backgroundColor: AppColors.surfaceVariant,
                          showCheckmark: false,
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ),
          const Divider(height: 1),

          // Product List
          Expanded(
            child: Obx(() {
              final products = controller.filteredProducts;
              if (products.isEmpty) {
                return EmptyState(
                  icon: Icons.restaurant_menu_rounded,
                  title: 'No Dishes in this Category',
                  message: 'Add dishes to this category to populate your menu.',
                  buttonText: 'Add New Dish',
                  onButtonPressed: () =>
                      Get.to(() => const AddEditProductScreen()),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return _BusinessProductCard(
                    product: product,
                    onToggleStock: () => controller.toggleProductStock(product),
                    onEdit: () =>
                        Get.to(() => AddEditProductScreen(product: product)),
                    onDelete: () =>
                        _confirmDelete(context, controller, product),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context,
      MenuManagementController controller, ProductModel product) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Dish?'),
        content: Text(
            'Are you sure you want to remove "${product.name}" from the menu?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Get.back();
              controller.deleteProduct(product.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _BusinessProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onToggleStock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BusinessProductCard({
    required this.product,
    required this.onToggleStock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: product.isAvailable ? AppColors.border : Colors.grey.shade300,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dish Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 72,
              height: 72,
              child: product.image != null && product.image!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: product.image!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          const ShimmerBox(width: 72, height: 72),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.fastfood_rounded,
                            color: AppColors.textTertiary),
                      ),
                    )
                  : Container(
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.fastfood_rounded,
                          color: AppColors.textTertiary),
                    ),
            ),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: product.isAvailable
                              ? AppColors.textPrimary
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                    if (product.isFeatured)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '★ Featured',
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  product.description,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.priceDisplay,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: product.isAvailable
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          product.isAvailable ? 'In Stock' : 'Out of Stock',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: product.isAvailable
                                ? AppColors.orderCompleted
                                : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: product.isAvailable,
                            activeThumbColor: AppColors.orderCompleted,
                            onChanged: (_) => onToggleStock(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Menu Actions
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                size: 20, color: AppColors.textSecondary),
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Edit Dish'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
