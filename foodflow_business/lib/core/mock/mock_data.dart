import '../../features/auth/domain/models/user_model.dart';
import '../../features/business/domain/models/business_model.dart';
import '../../features/menu/domain/models/category_model.dart';
import '../../features/menu/domain/models/product_model.dart';
import '../../features/orders/domain/models/order_model.dart';
import '../../features/analytics/domain/models/analytics_model.dart';
import '../constants/app_enums.dart';

class MockData {
  static const String demoEmail = 'partner@foodflow.com';
  static const String demoPassword = 'password123';

  // Demo Business Owner User
  static final UserModel businessUser = UserModel(
    id: 'usr_partner_001',
    name: 'Marco Rossi',
    email: demoEmail,
    phone: '+1 (555) 987-6543',
    role: UserRole.businessOwner,
    businessId: 'biz_001',
    profileImage: null,
    fcmTokens: ['fcm_business_token'],
    createdAt: DateTime.now().subtract(const Duration(days: 120)),
    updatedAt: DateTime.now(),
  );

  // Business Model (Bella Italia Ristorante)
  static final BusinessModel business = BusinessModel(
    id: 'biz_001',
    name: 'Bella Italia Ristorante',
    description: 'Authentic wood-fired pizzas, handmade pastas, and Italian desserts.',
    businessType: BusinessType.restaurant,
    logo: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=300&q=80',
    coverImage: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
    address: const BusinessAddress(
      street: '42 Orchard Lane',
      city: 'Metropolis',
      state: 'NY',
      pincode: '10001',
    ),
    phone: '+1 (555) 345-6789',
    status: BusinessStatus.active,
    isOpen: true,
    openingTime: '11:00 AM',
    closingTime: '10:30 PM',
    supportedOrderTypes: [OrderType.delivery, OrderType.pickup],
    ownerId: 'usr_partner_001',
    rating: 4.8,
    reviewCount: 342,
    createdAt: DateTime.now().subtract(const Duration(days: 120)),
    updatedAt: DateTime.now(),
  );

  // Categories
  static final List<CategoryModel> categories = [
    CategoryModel(
      id: 'cat_001',
      businessId: 'biz_001',
      name: 'Wood-Fired Pizza',
      description: 'Handcrafted sourdough crust with San Marzano sauce',
      image: null,
      sortOrder: 1,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    CategoryModel(
      id: 'cat_002',
      businessId: 'biz_001',
      name: 'Fresh Pastas',
      description: 'Made in-house daily with farm fresh eggs',
      image: null,
      sortOrder: 2,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    CategoryModel(
      id: 'cat_003',
      businessId: 'biz_001',
      name: 'Dolci & Drinks',
      description: 'Desserts and beverages',
      image: null,
      sortOrder: 3,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  // Products
  static final List<ProductModel> products = [
    ProductModel(
      id: 'prod_001',
      businessId: 'biz_001',
      categoryId: 'cat_001',
      name: 'Margherita Burrata Pizza',
      description: 'San Marzano tomato sauce, creamy fresh burrata, fragrant basil, and olive oil.',
      image: 'https://images.unsplash.com/photo-1604382355076-af4b0eb60143?w=600&q=80',
      price: 450,
      isAvailable: true,
      isFeatured: true,
      options: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ProductModel(
      id: 'prod_002',
      businessId: 'biz_001',
      categoryId: 'cat_001',
      name: 'Truffle Wild Mushroom Pizza',
      description: 'Fontina, roasted portobello & cremini mushrooms, white truffle oil, and thyme.',
      image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=600&q=80',
      price: 520,
      isAvailable: true,
      isFeatured: true,
      options: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ProductModel(
      id: 'prod_003',
      businessId: 'biz_001',
      categoryId: 'cat_002',
      name: 'Handcrafted Truffle Fettuccine',
      description: 'Egg fettuccine pasta in rich black truffle cream sauce with Parmigiano-Reggiano.',
      image: 'https://images.unsplash.com/photo-1621996346565-e3d5d6281699?w=600&q=80',
      price: 480,
      isAvailable: true,
      isFeatured: true,
      options: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ProductModel(
      id: 'prod_004',
      businessId: 'biz_001',
      categoryId: 'cat_003',
      name: 'Classic Venetian Tiramisu',
      description: 'Espresso-soaked ladyfingers, velvety mascarpone cream, and dark cocoa.',
      image: 'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?w=600&q=80',
      price: 260,
      isAvailable: true,
      isFeatured: false,
      options: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  // Orders
  static final List<OrderModel> orders = [
    OrderModel(
      id: 'ord_001',
      userId: 'usr_cust_001',
      businessId: 'biz_001',
      orderNumber: '#FF-8842',
      items: const [
        OrderItem(
          productId: 'prod_001',
          name: 'Margherita Burrata Pizza',
          basePrice: 450,
          quantity: 2,
          selectedOptions: [],
          specialInstructions: 'Extra basil leaves',
          itemTotal: 900,
        ),
      ],
      subtotal: 900,
      discount: 50,
      tax: 45,
      total: 895,
      orderType: OrderType.delivery,
      paymentMethod: PaymentMethod.online,
      paymentStatus: PaymentStatus.paid,
      orderStatus: OrderStatus.pending,
      customerName: 'Sophie Williams',
      customerPhone: '+1 (555) 321-4567',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    OrderModel(
      id: 'ord_002',
      userId: 'usr_cust_002',
      businessId: 'biz_001',
      orderNumber: '#FF-8840',
      items: const [
        OrderItem(
          productId: 'prod_003',
          name: 'Handcrafted Truffle Fettuccine',
          basePrice: 480,
          quantity: 1,
          selectedOptions: [],
          specialInstructions: 'No cheese on top',
          itemTotal: 480,
        ),
        OrderItem(
          productId: 'prod_004',
          name: 'Classic Venetian Tiramisu',
          basePrice: 260,
          quantity: 1,
          selectedOptions: [],
          specialInstructions: '',
          itemTotal: 260,
        ),
      ],
      subtotal: 740,
      discount: 0,
      tax: 37,
      total: 777,
      orderType: OrderType.pickup,
      paymentMethod: PaymentMethod.cash,
      paymentStatus: PaymentStatus.pending,
      orderStatus: OrderStatus.preparing,
      customerName: 'David Miller',
      customerPhone: '+1 (555) 654-3210',
      createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    OrderModel(
      id: 'ord_003',
      userId: 'usr_cust_003',
      businessId: 'biz_001',
      orderNumber: '#FF-8835',
      items: const [
        OrderItem(
          productId: 'prod_002',
          name: 'Truffle Wild Mushroom Pizza',
          basePrice: 520,
          quantity: 1,
          selectedOptions: [],
          specialInstructions: '',
          itemTotal: 520,
        ),
      ],
      subtotal: 520,
      discount: 0,
      tax: 26,
      total: 546,
      orderType: OrderType.pickup,
      paymentMethod: PaymentMethod.online,
      paymentStatus: PaymentStatus.paid,
      orderStatus: OrderStatus.ready,
      customerName: 'Emma Watson',
      customerPhone: '+1 (555) 789-1234',
      createdAt: DateTime.now().subtract(const Duration(minutes: 35)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  // Analytics Summary
  static final BusinessAnalyticsSummary analyticsSummary = BusinessAnalyticsSummary(
    todayRevenue: 4850.0,
    todayOrders: 14,
    weeklyRevenue: 34200.0,
    weeklyOrders: 98,
    averageOrderValue: 348.97,
    weeklySales: const [
      DailySalesData(dayLabel: 'Mon', revenue: 4200, orderCount: 12),
      DailySalesData(dayLabel: 'Tue', revenue: 3800, orderCount: 10),
      DailySalesData(dayLabel: 'Wed', revenue: 5100, orderCount: 15),
      DailySalesData(dayLabel: 'Thu', revenue: 4900, orderCount: 14),
      DailySalesData(dayLabel: 'Fri', revenue: 6800, orderCount: 20),
      DailySalesData(dayLabel: 'Sat', revenue: 7200, orderCount: 22),
      DailySalesData(dayLabel: 'Sun', revenue: 4850, orderCount: 14),
    ],
    topSellingItems: const [
      TopSellingItem(productId: 'prod_001', name: 'Margherita Burrata Pizza', quantitySold: 42, totalRevenue: 18900),
      TopSellingItem(productId: 'prod_003', name: 'Truffle Fettuccine', quantitySold: 28, totalRevenue: 13440),
      TopSellingItem(productId: 'prod_004', name: 'Classic Tiramisu', quantitySold: 24, totalRevenue: 6240),
    ],
    ordersByStatus: const {
      'pending': 1,
      'accepted': 0,
      'preparing': 1,
      'ready': 1,
      'completed': 11,
    },
  );
}
