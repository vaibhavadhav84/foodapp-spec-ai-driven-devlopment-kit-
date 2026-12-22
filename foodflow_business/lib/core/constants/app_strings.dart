/// App strings and collection names for Business App
class AppStrings {
  AppStrings._();

  static const String appName = 'FoodFlow Business';
  static const String appTagline = 'Manage your food business effortlessly';

  // Auth
  static const String loginTitle = 'Welcome Back, Partner!';
  static const String loginSubtitle = 'Sign in to manage your orders & menu';
  static const String registerTitle = 'Register Your Business';
  static const String registerSubtitle = 'Join FoodFlow to start receiving orders';
  static const String emailLabel = 'Email Address';
  static const String passwordLabel = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String login = 'Sign In';
  static const String register = 'Register Business';
  static const String donTHaveAccount = "Don't have a partner account? ";
  static const String alreadyHaveAccount = 'Already have a partner account? ';

  // Dashboard
  static const String dashboard = 'Dashboard';
  static const String liveOrders = 'Live Orders';
  static const String menu = 'Menu';
  static const String analytics = 'Analytics';
  static const String settings = 'Settings';

  // Order Actions
  static const String acceptOrder = 'Accept Order';
  static const String startPreparing = 'Start Preparing';
  static const String markReady = 'Mark as Ready';
  static const String completeOrder = 'Complete Order';
  static const String rejectOrder = 'Reject Order';

  // Empty states
  static const String noOrders = 'No orders right now';
  static const String noOrdersSubtitle = 'New incoming orders will appear here in real-time';
  static const String noProducts = 'No products added yet';
  static const String noProductsSubtitle = 'Start creating your menu by adding products';
}

class FirebaseCollections {
  FirebaseCollections._();

  static const String businessOwners = 'businessOwners';
  static const String businesses = 'businesses';
  static const String categories = 'categories';
  static const String products = 'products';
  static const String orders = 'orders';
  static const String carts = 'carts';
  static const String merchantReviews = 'merchantReviews';
}
