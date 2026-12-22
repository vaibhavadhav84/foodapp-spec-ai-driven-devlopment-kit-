import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/order_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  OrderType _orderType = OrderType.pickup;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _isPlacing = false;

  CartController get _cart => Get.find();
  AuthController get _auth => Get.find();

  Future<void> _placeOrder() async {
    final uid = _auth.currentUser?.id;
    final cart = _cart.currentCart;
    if (_isPlacing || uid == null || cart == null) return;

    setState(() => _isPlacing = true);
    try {
      final repo = OrderRepository();
      final order = await repo.placeOrder(
        userId: uid,
        cart: cart,
        orderType: _orderType,
        paymentMethod: _paymentMethod,
      );
      if (!mounted || _auth.currentUser?.id != uid) return;
      Get.offAllNamed(AppRoutes.orderConfirmation, arguments: order);
    } catch (e) {
      if (!mounted || _auth.currentUser?.id != uid) return;
      final message = switch (e) {
        CheckoutFailure.storeUnavailable =>
          'This store is not taking orders. Your cart is saved.',
        CheckoutFailure.cartChanged =>
          'Your cart has changed. Check your cart and order history.',
        _ => 'Check your order history before trying again.',
      };
      Get.snackbar(
        'Order unconfirmed',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _isPlacing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(AppStrings.checkout, style: AppTextStyles.h3)),
      body: Obx(() {
        final cart = _cart.currentCart;
        if (cart == null) {
          return const Center(child: Text('Cart is empty'));
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Order Summary
                  _SectionCard(
                    title: AppStrings.orderSummary,
                    child: Column(
                      children: [
                        ...cart.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Text(
                                  '${item.quantity}x',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                      if (item.optionsSummary.isNotEmpty)
                                        Text(
                                          item.optionsSummary,
                                          style: AppTextStyles.bodySmall,
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  item.priceDisplay,
                                  style: AppTextStyles.labelMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 20),
                        _PriceRow(
                          label: AppStrings.subtotal,
                          value: '₹${cart.subtotal.toStringAsFixed(0)}',
                        ),
                        const SizedBox(height: 6),
                        _PriceRow(
                          label: 'Tax (5%)',
                          value: '₹${cart.tax.toStringAsFixed(0)}',
                        ),
                        const Divider(height: 16),
                        _PriceRow(
                          label: AppStrings.total,
                          value:
                              '₹${(cart.subtotal + cart.tax).toStringAsFixed(0)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Order Type
                  _SectionCard(
                    title: AppStrings.orderType,
                    child: Column(
                      children: OrderType.values.map((type) {
                        return RadioListTile<OrderType>(
                          value: type,
                          // ignore: deprecated_member_use
                          groupValue: _orderType,
                          // ignore: deprecated_member_use
                          onChanged: (v) => setState(() => _orderType = v!),
                          title: Text(
                            type.label,
                            style: AppTextStyles.bodyMedium,
                          ),
                          activeColor: AppColors.primary,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Payment Method
                  _SectionCard(
                    title: AppStrings.paymentMethod,
                    child: Column(
                      children: PaymentMethod.values.map((method) {
                        return RadioListTile<PaymentMethod>(
                          value: method,
                          // ignore: deprecated_member_use
                          groupValue: _paymentMethod,
                          // ignore: deprecated_member_use
                          onChanged: (v) => setState(() => _paymentMethod = v!),
                          title: Text(
                            method.label,
                            style: AppTextStyles.bodyMedium,
                          ),
                          activeColor: AppColors.primary,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Place Order button
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).padding.bottom + 16,
              ),
              color: AppColors.surface,
              child: AppButton(
                label: AppStrings.placeOrder,
                onPressed: _placeOrder,
                isLoading: _isPlacing,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h4),
          const SizedBox(height: 12),
          child,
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
