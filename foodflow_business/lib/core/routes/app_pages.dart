import 'package:get/get.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/orders/presentation/screens/live_orders_screen.dart';
import '../../features/menu/presentation/screens/menu_management_screen.dart';
import '../../features/menu/presentation/screens/add_edit_product_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/edit_business_profile_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const MerchantGate(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const MerchantGate(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const MerchantGate(register: true),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MerchantGate(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => MerchantGate(approvedPage: () => const DashboardScreen()),
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => MerchantGate(approvedPage: () => const LiveOrdersScreen()),
    ),
    GetPage(
      name: AppRoutes.menu,
      page: () => MerchantGate(approvedPage: () => const MenuManagementScreen()),
    ),
    GetPage(
      name: AppRoutes.addProduct,
      page: () => MerchantGate(approvedPage: () => const AddEditProductScreen()),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.analytics,
      page: () => MerchantGate(approvedPage: () => const AnalyticsScreen()),
    ),
    GetPage(
      name: AppRoutes.businessSettings,
      page: () => MerchantGate(approvedPage: () => const SettingsScreen()),
    ),
    GetPage(
      name: AppRoutes.editBusiness,
      page: () => MerchantGate(approvedPage: () => const EditBusinessProfileScreen()),
      transition: Transition.rightToLeft,
    ),
  ];
}
