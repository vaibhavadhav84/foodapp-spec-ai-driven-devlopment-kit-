import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../controllers/orders_controller.dart';
import '../../domain/models/order_model.dart';
import 'order_detail_screen.dart';

class LiveOrdersScreen extends StatelessWidget {
  const LiveOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrdersController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Orders & Kitchen'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Obx(() {
              final newCount = controller.newOrdersCount;
              final prepCount = controller.preparingOrders.length;
              final readyCount = controller.readyOrders.length;

              final tabItems = [
                'New ($newCount)',
                'Preparing ($prepCount)',
                'Ready ($readyCount)',
                'Past Orders',
              ];

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(tabItems.length, (index) {
                    final isSelected =
                        controller.selectedTabIndex.value == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tabItems[index]),
                        selected: isSelected,
                        onSelected: (_) {
                          controller.selectedTabIndex.value = index;
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: AppTextStyles.labelMedium.copyWith(
                          color:
                              isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        backgroundColor: AppColors.surfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
          const Divider(height: 1),

          // Orders List
          Expanded(
            child: Obx(() {
              final orders = controller.filteredOrders;
              if (orders.isEmpty) {
                return const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No Orders in this queue',
                  message: 'Orders in this status category will appear here.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _BusinessOrderCard(
                    order: order,
                    onTap: () => Get.to(() => OrderDetailScreen(order: order)),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _BusinessOrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _BusinessOrderCard({required this.order, required this.onTap});

  void _showRejectDialog(BuildContext context, OrdersController controller) {
    final reasonController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('Reject Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please provide a reason for rejecting this order so the customer is informed:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'e.g. Out of ingredients / Kitchen closed',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              final reason = reasonController.text.trim().isNotEmpty
                  ? reasonController.text.trim()
                  : 'Unable to fulfill order at this time';
              Get.back();
              controller.rejectOrder(order.id, reason);
            },
            child: const Text('Reject Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrdersController>();
    final timeFormatted = DateFormat('hh:mm a').format(order.createdAt);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${order.orderNumber.isNotEmpty ? order.orderNumber : order.id.substring(0, 6).toUpperCase()}',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('• $timeFormatted', style: AppTextStyles.bodySmall),
                    ],
                  ),
                  StatusBadge.fromOrderStatus(order.orderStatus),
                ],
              ),
            ),

            // Order Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Items summary
                  ...order.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item.quantity}x',
                              style: AppTextStyles.labelSmall.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: AppTextStyles.bodyLarge
                                        .copyWith(fontWeight: FontWeight.w600)),
                                if (item.selectedOptions.isNotEmpty)
                                  Text(
                                    item.optionsSummary,
                                    style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary),
                                  ),
                                if (item.specialInstructions.isNotEmpty)
                                  Text(
                                    'Note: "${item.specialInstructions}"',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.amber.shade900,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${item.itemTotal.toStringAsFixed(0)}',
                            style: AppTextStyles.titleMedium,
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),

                  // Order Total & Type
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            order.orderType == OrderType.delivery
                                ? Icons.delivery_dining_rounded
                                : Icons.shopping_bag_outlined,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            order.orderType.label,
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '• ${order.paymentMethod.label}',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                      Text(
                        'Total: ${order.totalDisplay}',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons based on Status
                  _buildActionButtons(context, controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, OrdersController controller) {
    switch (order.orderStatus) {
      case OrderStatus.pending:
        return Row(
          children: [
            Expanded(
              flex: 2,
              child: AppButton(
                text: 'Reject',
                isOutlined: true,
                textColor: AppColors.error,
                onPressed: () => _showRejectDialog(context, controller),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: AppButton(
                text: 'Accept Order',
                icon: Icons.check_circle_rounded,
                backgroundColor: AppColors.primary,
                onPressed: () => controller.acceptOrder(order.id),
              ),
            ),
          ],
        );

      case OrderStatus.accepted:
        return AppButton(
          text: 'Start Preparing Food',
          icon: Icons.outdoor_grill_rounded,
          backgroundColor: AppColors.orderPreparing,
          onPressed: () => controller.startPreparingOrder(order.id),
        );

      case OrderStatus.preparing:
        return AppButton(
          text: 'Mark as Ready for Pickup',
          icon: Icons.notifications_active_rounded,
          backgroundColor: AppColors.orderReady,
          onPressed: () => controller.markOrderReady(order.id),
        );

      case OrderStatus.ready:
        return AppButton(
          text: 'Complete / Handed Over',
          icon: Icons.done_all_rounded,
          backgroundColor: AppColors.orderCompleted,
          onPressed: () => controller.completeOrder(order.id),
        );

      case OrderStatus.completed:
      case OrderStatus.rejected:
      case OrderStatus.cancelled:
        return Center(
          child: Text(
            'Order ${order.orderStatus.label}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
    }
  }
}
