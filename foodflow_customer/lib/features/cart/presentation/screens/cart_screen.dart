import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/app_routes.dart';
import '../controllers/cart_controller.dart';
import '../../domain/models/cart_model.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cart = Get.find();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.cart, style: AppTextStyles.h3),
        actions: [
          Obx(() {
            if (cart.isEmpty) return const SizedBox();
            return TextButton(
              onPressed: () => _confirmClearCart(cart),
              child: Text(
                AppStrings.clearCart,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.error,
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (cart.errorMessage.isNotEmpty) {
          return Center(child: Text(cart.errorMessage.value));
        }
        if (cart.isEmpty) {
          return EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: AppStrings.emptyCart,
            subtitle: AppStrings.emptyCartSubtitle,
            action: () => Get.back(),
            actionLabel: 'Browse Food',
          );
        }

        final cartModel = cart.currentCart!;

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Items list
                  ...cartModel.items
                      .map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _CartItemCard(item: item, cart: cart),
                          )),

                  const SizedBox(height: 16),

                  // Price summary
                  _PriceSummary(cartModel: cartModel),
                ],
              ),
            ),

            // Checkout button
            _CheckoutBar(cartModel: cartModel),
          ],
        );
      }),
    );
  }

  void _confirmClearCart(CartController cart) {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text(
            'Are you sure you want to remove all items?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              cart.clearCart();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item, required this.cart});

  final CartItem item;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: item.image != null
                ? CachedNetworkImage(
                    imageUrl: item.image!,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => _ImgPlaceholder(),
                  )
                : _ImgPlaceholder(),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTextStyles.labelLarge),
                if (item.optionsSummary.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.optionsSummary,
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.priceDisplay, style: AppTextStyles.price),
                    _SmallQuantityStepper(item: item, cart: cart),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImgPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 64,
        height: 64,
        color: AppColors.surfaceVariant,
        child: const Center(
            child: Text('🍽️', style: TextStyle(fontSize: 28))),
      );
}

class _SmallQuantityStepper extends StatelessWidget {
  const _SmallQuantityStepper({required this.item, required this.cart});

  final CartItem item;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () =>
              cart.updateQuantity(item.productId, item.quantity - 1),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.remove, size: 14),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            item.quantity.toString(),
            style: AppTextStyles.labelLarge,
          ),
        ),
        GestureDetector(
          onTap: () =>
              cart.updateQuantity(item.productId, item.quantity + 1),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                const Icon(Icons.add, size: 14, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _PriceSummary extends StatelessWidget {
  const _PriceSummary({required this.cartModel});
  final CartModel cartModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          _PriceRow(
              label: AppStrings.subtotal,
              value: '₹${cartModel.subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          _PriceRow(
              label: 'Tax (5% GST)',
              value: '₹${cartModel.tax.toStringAsFixed(0)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _PriceRow(
            label: AppStrings.total,
            value:
                '₹${(cartModel.subtotal + cartModel.tax).toStringAsFixed(0)}',
            isBold: true,
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold ? AppTextStyles.h4 : AppTextStyles.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: isBold
              ? style.copyWith(color: AppColors.primary)
              : style.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cartModel});
  final CartModel cartModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: AppButton(
        label:
            '${AppStrings.checkout}  •  ₹${(cartModel.subtotal + cartModel.tax).toStringAsFixed(0)}',
        onPressed: () => Get.toNamed(AppRoutes.checkout),
      ),
    );
  }
}
