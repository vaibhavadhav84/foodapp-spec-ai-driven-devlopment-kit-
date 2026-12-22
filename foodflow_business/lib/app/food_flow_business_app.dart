import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../core/constants/app_strings.dart';
import '../core/routes/app_pages.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/business/presentation/controllers/business_controller.dart';
import '../features/orders/presentation/controllers/orders_controller.dart';
import '../features/menu/presentation/controllers/menu_controller.dart';
import '../features/analytics/presentation/controllers/analytics_controller.dart';

class FoodFlowBusinessApp extends StatelessWidget {
  const FoodFlowBusinessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      initialBinding: InitialBindings(),
      defaultTransition: Transition.cupertino,
    );
  }
}

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<BusinessController>(BusinessController(), permanent: true);
    Get.put<OrdersController>(OrdersController(), permanent: true);
    Get.put<MenuManagementController>(MenuManagementController(), permanent: true);
    Get.put<AnalyticsController>(AnalyticsController(), permanent: true);
  }
}
