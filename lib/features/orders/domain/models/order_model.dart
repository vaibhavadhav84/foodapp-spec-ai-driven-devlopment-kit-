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
  final String? customerName;
  final String? customerPhone;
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
    this.customerName,
    this.customerPhone,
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
      customerName: data['customerName'] as String?,
      customerPhone: data['customerPhone'] as String?,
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
        'customerName': customerName,
        'customerPhone': customerPhone,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  OrderModel copyWith({
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    String? rejectionReason,
    DateTime? updatedAt,
  }) =>
      OrderModel(
        id: id,
        userId: userId,
        businessId: businessId,
        orderNumber: orderNumber,
        items: items,
        subtotal: subtotal,
        discount: discount,
        tax: tax,
        total: total,
        orderType: orderType,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        orderStatus: orderStatus ?? this.orderStatus,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        customerName: customerName,
        customerPhone: customerPhone,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  bool get isActive => orderStatus.isActive;
  bool get isPending => orderStatus == OrderStatus.pending;
  bool get isAccepted => orderStatus == OrderStatus.accepted;
  bool get isPreparing => orderStatus == OrderStatus.preparing;
  bool get isReady => orderStatus == OrderStatus.ready;
  bool get isCompleted => orderStatus == OrderStatus.completed;
  bool get isCancelled =>
      orderStatus == OrderStatus.cancelled || orderStatus == OrderStatus.rejected;

  int get totalItemCount => items.fold(0, (totalCount, i) => totalCount + i.quantity);
  String get totalDisplay => '₹${total.toStringAsFixed(0)}';
  String get subtotalDisplay => '₹${subtotal.toStringAsFixed(0)}';
}
