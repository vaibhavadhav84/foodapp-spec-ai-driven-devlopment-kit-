/// Business App Route Names
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';

  // Dashboard
  static const String dashboard = '/dashboard';

  // Orders
  static const String orders = '/orders';
  static const String orderDetail = '/order-detail';

  // Menu management
  static const String menu = '/menu';
  static const String addProduct = '/menu/add-product';
  static const String editProduct = '/menu/edit-product';
  static const String addCategory = '/menu/add-category';

  // Analytics
  static const String analytics = '/analytics';

  // Profile / Settings
  static const String profile = '/profile';
  static const String businessSettings = '/settings';
  static const String editBusiness = '/settings/edit-business';
  static const String staffManagement = '/settings/staff';
  static const String openingHours = '/settings/hours';
}
