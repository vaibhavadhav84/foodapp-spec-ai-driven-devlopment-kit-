/// App-wide string constants
class AppStrings {
  AppStrings._();

  static const String appName = 'FoodFlow';
  static const String tagline = 'Order food, anytime.';

  // Auth
  static const String login = 'Login';
  static const String register = 'Create Account';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String name = 'Full Name';
  static const String phone = 'Phone Number';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account? ";
  static const String hasAccount = 'Already have an account? ';
  static const String signUp = 'Sign Up';
  static const String signIn = 'Sign In';
  static const String continueAsGuest = 'Continue as Guest';

  // Navigation
  static const String home = 'Home';
  static const String search = 'Search';
  static const String orders = 'Orders';
  static const String profile = 'Profile';

  // Home
  static const String goodMorning = 'Good Morning';
  static const String goodAfternoon = 'Good Afternoon';
  static const String goodEvening = 'Good Evening';
  static const String whatCraving = "What are you craving today?";
  static const String searchHint = 'Search food, café, restaurant...';
  static const String categories = 'Categories';
  static const String popularNearYou = 'Popular Near You';
  static const String recommendedBusinesses = 'Recommended Businesses';
  static const String seeAll = 'See All';

  // Business
  static const String menu = 'Menu';
  static const String openNow = 'Open Now';
  static const String closed = 'Closed';
  static const String rating = 'Rating';

  // Product
  static const String addToCart = 'Add to Cart';
  static const String quantity = 'Quantity';
  static const String specialInstructions = 'Special Instructions';
  static const String specialInstructionsHint =
      'Any special requests? (optional)';
  static const String size = 'Size';
  static const String addons = 'Add-ons';
  static const String variants = 'Variants';

  // Cart
  static const String cart = 'Cart';
  static const String emptyCart = 'Your cart is empty';
  static const String emptyCartSubtitle = 'Add items from a restaurant to start an order';
  static const String subtotal = 'Subtotal';
  static const String discount = 'Discount';
  static const String tax = 'Tax';
  static const String total = 'Total';
  static const String checkout = 'Checkout';
  static const String removeItem = 'Remove';
  static const String clearCart = 'Clear Cart';

  // Checkout
  static const String orderSummary = 'Order Summary';
  static const String orderType = 'Order Type';
  static const String pickup = 'Pickup';
  static const String delivery = 'Delivery';
  static const String paymentMethod = 'Payment Method';
  static const String cashPayAtCounter = 'Cash / Pay at Counter';
  static const String onlinePayment = 'Online Payment';
  static const String placeOrder = 'Place Order';
  static const String couponCode = 'Have a coupon?';
  static const String applyCoupon = 'Apply';

  // Orders
  static const String orderHistory = 'Your Orders';
  static const String trackOrder = 'Track Order';
  static const String reorder = 'Order Again';
  static const String noOrders = 'No orders yet';
  static const String noOrdersSubtitle = 'Your order history will appear here';
  static const String orderConfirmed = 'Order Confirmed!';
  static const String orderNumber = 'Order #';

  // Order Status
  static const String pending = 'Pending';
  static const String accepted = 'Accepted';
  static const String preparing = 'Preparing';
  static const String ready = 'Ready for Pickup';
  static const String completed = 'Completed';
  static const String rejected = 'Rejected';
  static const String cancelled = 'Cancelled';

  // Profile
  static const String editProfile = 'Edit Profile';
  static const String myOrders = 'My Orders';
  static const String notifications = 'Notifications';
  static const String helpSupport = 'Help & Support';
  static const String termsConditions = 'Terms & Conditions';
  static const String privacyPolicy = 'Privacy Policy';

  // Errors
  static const String somethingWentWrong = 'Something went wrong';
  static const String networkError = 'Check your internet connection';
  static const String tryAgain = 'Try Again';
  static const String noData = 'No data available';

  // Validations
  static const String fieldRequired = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String invalidPhone = 'Please enter a valid phone number';
}

/// Firebase collection names
class FirebaseCollections {
  FirebaseCollections._();

  static const String customers = 'customers';
  static const String businesses = 'businesses';
  static const String categories = 'categories';
  static const String products = 'products';
  static const String carts = 'carts';
  static const String orders = 'orders';
  static const String coupons = 'coupons';
  static const String notifications = 'notifications';
  static const String reviews = 'reviews';
}

/// Storage paths
class StoragePaths {
  StoragePaths._();

  static String businessLogo(String businessId) =>
      'businesses/$businessId/logo';
  static String businessCover(String businessId) =>
      'businesses/$businessId/cover';
  static String productImage(String businessId, String productId) =>
      'businesses/$businessId/products/$productId';
  static String userProfile(String userId) => 'users/$userId/profile';
}
