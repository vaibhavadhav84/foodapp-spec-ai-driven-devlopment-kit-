import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/order_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/order_model.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.orderHistory, style: AppTextStyles.h3),
        automaticallyImplyLeading: false,
      ),
      body: Obx(() {
        final uid = auth.currentUser?.id;
        if (uid == null) {
          return EmptyState(
            icon: Icons.person_outline,
            title: 'Sign in to see orders',
            action: () => Get.toNamed(AppRoutes.login),
            actionLabel: AppStrings.signIn,
          );
        }

        return StreamBuilder<List<OrderModel>>(
          key: ValueKey(uid),
          stream: OrderRepository().watchUserOrders(uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (snapshot.hasError) {
              return const Center(child: Text('Unable to load your orders.'));
            }
            final orders = snapshot.data ?? [];

            if (orders.isEmpty) {
              return EmptyState(
                icon: Icons.receipt_long_outlined,
                title: AppStrings.noOrders,
                subtitle: AppStrings.noOrdersSubtitle,
                action: () {},
                actionLabel: 'Order Now',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) =>
                  _OrderCard(order: orders[i]),
            );
          },
        );
      }),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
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
    final dateStr = DateFormat('dd MMM, hh:mm a').format(order.createdAt);

    return GestureDetector(
      onTap: () => order.isActive
          ? Get.toNamed(AppRoutes.orderTracking, arguments: order.id)
          : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(order.orderNumber, style: AppTextStyles.h4),
                StatusBadge(
                  label: order.orderStatus.label,
                  color: _statusColor,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(dateStr, style: AppTextStyles.bodySmall),
            const SizedBox(height: 10),

            // Items summary
            Text(
              order.items.map((i) => '${i.quantity}x ${i.name}').join(', '),
              style: AppTextStyles.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const Divider(height: 20),

            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.totalDisplay,
                  style:
                      AppTextStyles.h4.copyWith(color: AppColors.primary),
                ),
                if (order.isActive)
                  TextButton.icon(
                    onPressed: () => Get.toNamed(
                      AppRoutes.orderTracking,
                      arguments: order.id,
                    ),
                    icon: const Icon(Icons.location_on_outlined,
                        size: 16),
                    label: const Text('Track'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: EdgeInsets.zero,
                    ),
                  )
                else if (order.isCompleted)
                  TextButton.icon(
                    onPressed: () => Get.toNamed(AppRoutes.main),
                    icon: const Icon(Icons.replay_rounded, size: 16),
                    label: const Text(AppStrings.reorder),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: EdgeInsets.zero,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
