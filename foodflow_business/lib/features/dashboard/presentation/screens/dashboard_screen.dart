import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../business/presentation/controllers/business_controller.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import '../../../orders/presentation/screens/order_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final businessController = Get.find<BusinessController>();
    final ordersController = Get.find<OrdersController>();
    final analyticsController = Get.find<AnalyticsController>();

    return Scaffold(
      appBar: AppBar(
        leading: const Center(child: FoodFlowLogo(size: 36)),
        titleSpacing: 4,
        title: Obx(() {
          final business = businessController.currentBusiness.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                business?.name ?? 'My Kitchen',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.h3,
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: (business?.isOpen ?? false)
                          ? AppColors.orderCompleted
                          : AppColors.textTertiary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (business?.isOpen ?? false) ? 'Accepting Orders' : 'Store Closed',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: (business?.isOpen ?? false)
                          ? AppColors.orderCompleted
                          : AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
        actions: [
          Obx(() {
            final isOpen =
                businessController.currentBusiness.value?.isOpen ?? false;
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Switch(
                value: isOpen,
                activeThumbColor: AppColors.orderCompleted,
                onChanged: (val) {
                  businessController.toggleStoreStatus(val);
                },
              ),
            );
          }),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pending Alert Banner if any
              Obx(() {
                final pendingCount = ordersController.newOrdersCount;
                if (pendingCount == 0) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF59E0B)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_rounded,
                          color: Color(0xFFD97706), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$pendingCount New Order${pendingCount > 1 ? "s" : ""} Pending!',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: const Color(0xFF92400E),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Tap to review and accept incoming orders',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: const Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          ordersController.selectedTabIndex.value = 0;
                          // Switch to orders tab
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD97706),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('View', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                );
              }),

              // Metrics Grid
              Text("Today's Overview", style: AppTextStyles.titleLarge),
              const SizedBox(height: 12),
              Obx(() {
                final summary = analyticsController.summary.value;
                final activeCount = ordersController.activeOrdersCount;

                return GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.15,
                  children: [
                    StatCard(
                      title: "Today's Revenue",
                      value: '₹${summary.todayRevenue.toStringAsFixed(0)}',
                      subtitle: '${summary.todayOrders} orders',
                      icon: Icons.currency_rupee_rounded,
                      iconColor: AppColors.primary,
                      iconBgColor: AppColors.primarySurface,
                    ),
                    StatCard(
                      title: 'Active Orders',
                      value: '$activeCount',
                      subtitle: 'In kitchen',
                      icon: Icons.outdoor_grill_rounded,
                      iconColor: AppColors.orderPreparing,
                      iconBgColor: AppColors.orderPreparingLight,
                    ),
                    StatCard(
                      title: 'New Requests',
                      value: '${ordersController.newOrdersCount}',
                      subtitle: 'Needs action',
                      icon: Icons.hourglass_top_rounded,
                      iconColor: AppColors.orderPending,
                      iconBgColor: AppColors.orderPendingLight,
                    ),
                    StatCard(
                      title: 'Ready for Pickup',
                      value: '${ordersController.readyOrders.length}',
                      subtitle: 'Awaiting customer',
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: AppColors.orderReady,
                      iconBgColor: AppColors.orderReadyLight,
                    ),
                  ],
                );
              }),

              const SizedBox(height: 24),

              // Quick Actions Row
              Text('Quick Actions', style: AppTextStyles.titleLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.add_circle_outline_rounded,
                      label: 'Add Dish',
                      color: AppColors.primary,
                      onTap: () => Get.toNamed(AppRoutes.addProduct),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.restaurant_menu_rounded,
                      label: 'Manage Menu',
                      color: Colors.teal,
                      onTap: () => Get.toNamed(AppRoutes.menu),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.bar_chart_rounded,
                      label: 'Analytics',
                      color: Colors.deepPurple,
                      onTap: () => Get.toNamed(AppRoutes.analytics),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Recent Orders
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Live Kitchen Queue', style: AppTextStyles.titleLarge),
                  TextButton(
                    onPressed: () {
                      // Navigate to orders tab
                    },
                    child: Text(
                      'View All',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Obx(() {
                final orders = ordersController.allOrders.take(5).toList();
                if (orders.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No Orders Yet',
                    message: 'Orders placed by customers will show up here live.',
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _OrderListTile(
                      order: order,
                      onTap: () => Get.to(() => OrderDetailScreen(order: order)),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderListTile extends StatelessWidget {
  final dynamic order;
  final VoidCallback onTap;

  const _OrderListTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.receipt_rounded,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${order.orderNumber.isNotEmpty ? order.orderNumber : order.id.substring(0, 6).toUpperCase()}',
                        style: AppTextStyles.titleMedium,
                      ),
                      StatusBadge.fromOrderStatus(order.orderStatus),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.items.length} items • ${order.totalDisplay}',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textTertiary, size: 20),
          ],
        ),
      ),
    );
  }
}
