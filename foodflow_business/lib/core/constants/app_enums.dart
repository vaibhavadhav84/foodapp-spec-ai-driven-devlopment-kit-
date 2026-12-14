/// Business type enum
enum BusinessType {
  canteen('canteen', 'Canteen'),
  mess('mess', 'Mess'),
  cafe('cafe', 'Café'),
  restaurant('restaurant', 'Restaurant'),
  hotel('hotel', 'Hotel'),
  waffleShop('waffle_shop', 'Waffle Shop'),
  cakeShop('cake_shop', 'Cake Shop');

  const BusinessType(this.value, this.label);

  final String value;
  final String label;

  static BusinessType fromValue(String value) {
    return BusinessType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => BusinessType.restaurant,
    );
  }

  String get emoji {
    return switch (this) {
      BusinessType.canteen => '🏢',
      BusinessType.mess => '🍱',
      BusinessType.cafe => '☕',
      BusinessType.restaurant => '🍽️',
      BusinessType.hotel => '🏨',
      BusinessType.waffleShop => '🧇',
      BusinessType.cakeShop => '🎂',
    };
  }
}

/// Business status
enum BusinessStatus {
  pending('pending'),
  active('active'),
  suspended('suspended'),
  rejected('rejected');

  const BusinessStatus(this.value);
  final String value;

  static BusinessStatus fromValue(String value) {
    return BusinessStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => BusinessStatus.pending,
    );
  }
}

/// Order status enum
enum OrderStatus {
  pending('pending'),
  accepted('accepted'),
  preparing('preparing'),
  ready('ready'),
  completed('completed'),
  rejected('rejected'),
  cancelled('cancelled');

  const OrderStatus(this.value);
  final String value;

  static OrderStatus fromValue(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OrderStatus.pending,
    );
  }

  String get label {
    return switch (this) {
      OrderStatus.pending => 'New Order',
      OrderStatus.accepted => 'Accepted',
      OrderStatus.preparing => 'Preparing',
      OrderStatus.ready => 'Ready for Pickup',
      OrderStatus.completed => 'Completed',
      OrderStatus.rejected => 'Rejected',
      OrderStatus.cancelled => 'Cancelled',
    };
  }

  bool get isActive => [
        OrderStatus.pending,
        OrderStatus.accepted,
        OrderStatus.preparing,
        OrderStatus.ready,
      ].contains(this);

  bool get isTerminal => [
        OrderStatus.completed,
        OrderStatus.rejected,
        OrderStatus.cancelled,
      ].contains(this);
}

/// Order type
enum OrderType {
  pickup('pickup', 'Pickup'),
  delivery('delivery', 'Delivery');

  const OrderType(this.value, this.label);
  final String value;
  final String label;

  static OrderType fromValue(String value) {
    return OrderType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OrderType.pickup,
    );
  }
}

/// Payment method
enum PaymentMethod {
  cash('cash', 'Cash / Pay at Counter'),
  online('online', 'Online Payment');

  const PaymentMethod(this.value, this.label);
  final String value;
  final String label;

  static PaymentMethod fromValue(String value) {
    return PaymentMethod.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}

/// Payment status
enum PaymentStatus {
  pending('pending'),
  paid('paid'),
  refunded('refunded');

  const PaymentStatus(this.value);
  final String value;

  static PaymentStatus fromValue(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

/// User role
enum UserRole {
  customer('customer'),
  businessOwner('business_owner'),
  businessStaff('business_staff'),
  admin('admin');

  const UserRole(this.value);
  final String value;

  static UserRole fromValue(String value) {
    return UserRole.values.firstWhere(
      (e) => e.value == value,
      orElse: () => UserRole.businessOwner,
    );
  }
}

/// Product option type
enum ProductOptionType {
  size('size'),
  addon('addon'),
  variant('variant');

  const ProductOptionType(this.value);
  final String value;

  static ProductOptionType fromValue(String value) {
    return ProductOptionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ProductOptionType.addon,
    );
  }
}
