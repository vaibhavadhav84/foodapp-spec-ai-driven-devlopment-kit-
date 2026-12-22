import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/order_repository.dart';
import '../../domain/models/order_model.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderId = Get.arguments as String;
    final repo = OrderRepository();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Track Order', style: AppTextStyles.h3),
      ),
      body: StreamBuilder<OrderModel?>(
        stream: repo.watchOrder(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final order = snapshot.data;
          if (order == null) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Order not found',
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Status card
                _StatusCard(order: order),
                const SizedBox(height: 20),

                // Stepper
                _OrderStepper(status: order.orderStatus),
                const SizedBox(height: 20),

                // Order Items
                _OrderItemsCard(order: order),
                const SizedBox(height: 20),

                // Reorder button if completed
                if (order.orderStatus == OrderStatus.completed) ...[
                  AppButton(
                    label: 'Order Again',
                    onPressed: () => Get.offAllNamed(AppRoutes.main),
                    icon: Icons.replay_rounded,
                  ),
                ],

                // Cancel button if still pending
                if (order.orderStatus == OrderStatus.pending) ...[
                  AppButton(
                    label: 'Cancel Order',
                    onPressed: () => _confirmCancel(context, repo, orderId),
                    isOutlined: true,
                    color: AppColors.error,
                    textColor: AppColors.error,
                  ),
                ],

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmCancel(
      BuildContext context, OrderRepository repo, String orderId) {
    Get.dialog(
      AlertDialog(
        title: const Text('Cancel Order?'),
        content:
            const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await repo.cancelOrder(orderId);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.order});
  final OrderModel order;

  Color get _statusColor {
    return switch (order.orderStatus) {
      OrderStatus.pending => AppColors.statusPending,
      OrderStatus.accepted => AppColors.statusAccepted,
      OrderStatus.preparing => AppColors.statusPreparing,
      OrderStatus.ready => AppColors.statusReady,
      OrderStatus.completed => AppColors.statusCompleted,
      OrderStatus.rejected => AppColors.statusRejected,
      OrderStatus.cancelled => AppColors.statusCancelled,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _statusColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _statusIcon(order.orderStatus),
              color: _statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.orderStatus.label,
                  style: AppTextStyles.h3
                      .copyWith(color: _statusColor),
                ),
                Text(
                  order.orderNumber,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            order.totalDisplay,
            style: AppTextStyles.h4.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  IconData _statusIcon(OrderStatus status) {
    return switch (status) {
      OrderStatus.pending => Icons.hourglass_empty_rounded,
      OrderStatus.accepted => Icons.thumb_up_rounded,
      OrderStatus.preparing => Icons.restaurant_rounded,
      OrderStatus.ready => Icons.check_circle_rounded,
      OrderStatus.completed => Icons.done_all_rounded,
      OrderStatus.rejected => Icons.cancel_rounded,
      OrderStatus.cancelled => Icons.block_rounded,
    };
  }
}

class _OrderStepper extends StatelessWidget {
  const _OrderStepper({required this.status});
  final OrderStatus status;

  static const _steps = [
    OrderStatus.pending,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.completed,
  ];

  int get _currentStep {
    final idx = _steps.indexOf(status);
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.rejected ||
        status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                status == OrderStatus.rejected
                    ? 'Your order was rejected.'
                    : 'Your order was cancelled.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.error),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _steps.asMap().entries.map((entry) {
          final i = entry.key;
          final step = entry.value;
          final isDone = i <= _currentStep;
          final isLast = i == _steps.length - 1;

          return Expanded(
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppColors.primary
                            : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: isDone
                            ? Colors.white
                            : AppColors.textTertiary,
                        size: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _stepLabel(step),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDone
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        fontWeight: isDone
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 22),
                      color: i < _currentStep
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  String _stepLabel(OrderStatus status) {
    return switch (status) {
      OrderStatus.pending => 'Placed',
      OrderStatus.accepted => 'Accepted',
      OrderStatus.preparing => 'Preparing',
      OrderStatus.ready => 'Ready',
      OrderStatus.completed => 'Done',
      _ => '',
    };
  }
}

class _OrderItemsCard extends StatelessWidget {
  const _OrderItemsCard({required this.order});
  final OrderModel order;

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
          Text('Order Items', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          ...order.items.map((item) => Padding(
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
                      child: Text(item.name,
                          style: AppTextStyles.bodyMedium),
                    ),
                    Text(
                      '₹${item.itemTotal.toStringAsFixed(0)}',
                      style: AppTextStyles.labelMedium,
                    ),
                  ],
                ),
              )),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTextStyles.h4),
              Text(
                order.totalDisplay,
                style: AppTextStyles.h4.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
