import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:badges/badges.dart' as badges;
import '../../../../core/theme/app_colors.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import 'dashboard_screen.dart';
import '../../../orders/presentation/screens/live_orders_screen.dart';
import '../../../menu/presentation/screens/menu_management_screen.dart';
import '../../../analytics/presentation/screens/analytics_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    LiveOrdersScreen(),
    MenuManagementScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final ordersController = Get.find<OrdersController>();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          indicatorColor: AppColors.primarySurface,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Obx(() {
                final count = ordersController.newOrdersCount;
                if (count > 0) {
                  return badges.Badge(
                    badgeContent: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.orderPending),
                    child: const Icon(Icons.receipt_long_outlined),
                  );
                }
                return const Icon(Icons.receipt_long_outlined);
              }),
              selectedIcon: Obx(() {
                final count = ordersController.newOrdersCount;
                if (count > 0) {
                  return badges.Badge(
                    badgeContent: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.orderPending),
                    child: const Icon(Icons.receipt_long_rounded, color: AppColors.primary),
                  );
                }
                return const Icon(Icons.receipt_long_rounded, color: AppColors.primary);
              }),
              label: 'Orders',
            ),
            const NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon: Icon(Icons.restaurant_menu_rounded, color: AppColors.primary),
              label: 'Menu',
            ),
            const NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded, color: AppColors.primary),
              label: 'Analytics',
            ),
            const NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront_rounded, color: AppColors.primary),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
