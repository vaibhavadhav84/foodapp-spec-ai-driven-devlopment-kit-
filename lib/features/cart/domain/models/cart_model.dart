import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_enums.dart';

class SelectedOption {
  final String optionId;
  final String choiceId;
  final String choiceName;
  final double priceModifier;

  const SelectedOption({
    required this.optionId,
    required this.choiceId,
    required this.choiceName,
    required this.priceModifier,
  });

  factory SelectedOption.fromMap(Map<String, dynamic> map) => SelectedOption(
        optionId: map['optionId'] as String? ?? '',
        choiceId: map['choiceId'] as String? ?? '',
        choiceName: map['choiceName'] as String? ?? '',
        priceModifier: (map['priceModifier'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'optionId': optionId,
        'choiceId': choiceId,
        'choiceName': choiceName,
        'priceModifier': priceModifier,
      };
}

class CartItem {
  final String productId;
  final String name;
  final String? image;
  final double basePrice;
  final List<SelectedOption> selectedOptions;
  final int quantity;
  final String specialInstructions;

  const CartItem({
    required this.productId,
    required this.name,
    this.image,
    required this.basePrice,
    required this.selectedOptions,
    required this.quantity,
    required this.specialInstructions,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        productId: map['productId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        image: map['image'] as String?,
        basePrice: (map['basePrice'] as num?)?.toDouble() ?? 0.0,
        selectedOptions: (map['selectedOptions'] as List? ?? [])
            .map((o) => SelectedOption.fromMap(o as Map<String, dynamic>))
            .toList(),
        quantity: map['quantity'] as int? ?? 1,
        specialInstructions: map['specialInstructions'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'image': image,
        'basePrice': basePrice,
        'selectedOptions': selectedOptions.map((o) => o.toMap()).toList(),
        'quantity': quantity,
        'specialInstructions': specialInstructions,
        'itemTotal': itemTotal,
      };

  double get optionsTotal =>
      selectedOptions.fold(0.0, (sum, o) => sum + o.priceModifier);
  double get unitPrice => basePrice + optionsTotal;
  double get itemTotal => unitPrice * quantity;

  String get priceDisplay => '₹${itemTotal.toStringAsFixed(0)}';

  String get optionsSummary {
    if (selectedOptions.isEmpty) return '';
    return selectedOptions.map((o) => o.choiceName).join(', ');
  }

  CartItem copyWith({
    int? quantity,
    List<SelectedOption>? selectedOptions,
    String? specialInstructions,
  }) =>
      CartItem(
        productId: productId,
        name: name,
        image: image,
        basePrice: basePrice,
        selectedOptions: selectedOptions ?? this.selectedOptions,
        quantity: quantity ?? this.quantity,
        specialInstructions: specialInstructions ?? this.specialInstructions,
      );
}

class CartModel {
  final String userId;
  final String businessId;
  final List<CartItem> items;
  final DateTime updatedAt;

  const CartModel({
    required this.userId,
    required this.businessId,
    required this.items,
    required this.updatedAt,
  });

  factory CartModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CartModel(
      userId: doc.id,
      businessId: data['businessId'] as String? ?? '',
      items: (data['items'] as List? ?? [])
          .map((i) => CartItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'businessId': businessId,
        'items': items.map((i) => i.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.itemTotal);
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => items.isEmpty;

  double get tax => subtotal * 0.05; // 5% GST, configurable later

  double totalAfterDiscount(double discount) =>
      subtotal + tax - discount;
}

class OrderItem {
  final String productId;
  final String name;
  final String? image;
  final double basePrice;
  final List<SelectedOption> selectedOptions;
  final int quantity;
  final String specialInstructions;
  final double itemTotal;

  const OrderItem({
    required this.productId,
    required this.name,
    this.image,
    required this.basePrice,
    required this.selectedOptions,
    required this.quantity,
    required this.specialInstructions,
    required this.itemTotal,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        productId: map['productId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        image: map['image'] as String?,
        basePrice: (map['basePrice'] as num?)?.toDouble() ?? 0.0,
        selectedOptions: (map['selectedOptions'] as List? ?? [])
            .map((o) => SelectedOption.fromMap(o as Map<String, dynamic>))
            .toList(),
        quantity: map['quantity'] as int? ?? 1,
        specialInstructions: map['specialInstructions'] as String? ?? '',
        itemTotal: (map['itemTotal'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'image': image,
        'basePrice': basePrice,
        'selectedOptions': selectedOptions.map((o) => o.toMap()).toList(),
        'quantity': quantity,
        'specialInstructions': specialInstructions,
        'itemTotal': itemTotal,
      };

  factory OrderItem.fromCartItem(CartItem cartItem) => OrderItem(
        productId: cartItem.productId,
        name: cartItem.name,
        image: cartItem.image,
        basePrice: cartItem.basePrice,
        selectedOptions: cartItem.selectedOptions,
        quantity: cartItem.quantity,
        specialInstructions: cartItem.specialInstructions,
        itemTotal: cartItem.itemTotal,
      );

  String get optionsSummary {
    if (selectedOptions.isEmpty) return '';
    return selectedOptions.map((o) => o.choiceName).join(', ');
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String businessId;
  final String orderNumber;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final OrderType orderType;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final OrderStatus orderStatus;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.orderType,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      businessId: data['businessId'] as String? ?? '',
      orderNumber: data['orderNumber'] as String? ?? '',
      items: (data['items'] as List? ?? [])
          .map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (data['discount'] as num?)?.toDouble() ?? 0.0,
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      orderType: OrderType.fromValue(data['orderType'] as String? ?? 'pickup'),
      paymentMethod: PaymentMethod.fromValue(
          data['paymentMethod'] as String? ?? 'cash'),
      paymentStatus: PaymentStatus.fromValue(
          data['paymentStatus'] as String? ?? 'pending'),
      orderStatus: OrderStatus.fromValue(
          data['orderStatus'] as String? ?? 'pending'),
      rejectionReason: data['rejectionReason'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'businessId': businessId,
        'orderNumber': orderNumber,
        'items': items.map((i) => i.toMap()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'tax': tax,
        'total': total,
        'orderType': orderType.value,
        'paymentMethod': paymentMethod.value,
        'paymentStatus': paymentStatus.value,
        'orderStatus': orderStatus.value,
        'rejectionReason': rejectionReason,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  OrderModel copyWith({
    String? id,
    String? userId,
    String? businessId,
    String? orderNumber,
    List<OrderItem>? items,
    double? subtotal,
    double? discount,
    double? tax,
    double? total,
    OrderType? orderType,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    OrderStatus? orderStatus,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      OrderModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        businessId: businessId ?? this.businessId,
        orderNumber: orderNumber ?? this.orderNumber,
        items: items ?? this.items,
        subtotal: subtotal ?? this.subtotal,
        discount: discount ?? this.discount,
        tax: tax ?? this.tax,
        total: total ?? this.total,
        orderType: orderType ?? this.orderType,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        orderStatus: orderStatus ?? this.orderStatus,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  bool get isActive => orderStatus.isActive;
  bool get isCompleted => orderStatus == OrderStatus.completed;

  String get totalDisplay => '₹${total.toStringAsFixed(0)}';
  String get subtotalDisplay => '₹${subtotal.toStringAsFixed(0)}';
}
