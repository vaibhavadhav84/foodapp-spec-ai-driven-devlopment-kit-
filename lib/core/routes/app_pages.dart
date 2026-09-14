import 'package:get/get.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/main_screen.dart';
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
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardScreen(),
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => const LiveOrdersScreen(),
    ),
    GetPage(
      name: AppRoutes.menu,
      page: () => const MenuManagementScreen(),
    ),
    GetPage(
      name: AppRoutes.addProduct,
      page: () => const AddEditProductScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.analytics,
      page: () => const AnalyticsScreen(),
    ),
    GetPage(
      name: AppRoutes.businessSettings,
      page: () => const SettingsScreen(),
    ),
    GetPage(
      name: AppRoutes.editBusiness,
      page: () => const EditBusinessProfileScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
