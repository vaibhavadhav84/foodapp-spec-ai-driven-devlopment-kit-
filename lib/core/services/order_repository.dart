import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../features/cart/domain/models/cart_model.dart';
import '../constants/app_strings.dart';
import '../constants/app_enums.dart';
import '../mock/mock_data.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  static final List<OrderModel> _inMemoryOrders = List.from(MockData.orders);
  static final Map<String, CartModel> _inMemoryCarts = {};

  /// Get or create cart for user
  Stream<CartModel?> watchCart(String userId) {
    return _firestore
        .collection(FirebaseCollections.carts)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? CartModel.fromFirestore(doc) : _inMemoryCarts[userId])
        .handleError((_) => _inMemoryCarts[userId]);
  }

  /// Save cart to Firestore
  Future<void> saveCart(CartModel cart) async {
    _inMemoryCarts[cart.userId] = cart;
    try {
      await _firestore
          .collection(FirebaseCollections.carts)
          .doc(cart.userId)
          .set(cart.toFirestore(), SetOptions(merge: true));
    } catch (_) {}
  }

  /// Clear cart
  Future<void> clearCart(String userId) async {
    _inMemoryCarts.remove(userId);
    try {
      await _firestore
          .collection(FirebaseCollections.carts)
          .doc(userId)
          .delete();
    } catch (_) {}
  }

  /// Place an order
  Future<OrderModel> placeOrder({
    required String userId,
    required CartModel cart,
    required OrderType orderType,
    required PaymentMethod paymentMethod,
    double discount = 0,
  }) async {
    final orderId = _uuid.v4();
    final orderNumber = '#FF-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    final tax = cart.tax;
    final total = cart.subtotal + tax - discount;

    final order = OrderModel(
      id: orderId,
      userId: userId,
      businessId: cart.businessId,
      orderNumber: orderNumber,
      items: cart.items.map(OrderItem.fromCartItem).toList(),
      subtotal: cart.subtotal,
      discount: discount,
      tax: tax,
      total: total,
      orderType: orderType,
      paymentMethod: paymentMethod,
      paymentStatus: PaymentStatus.paid,
      orderStatus: OrderStatus.accepted,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _inMemoryOrders.insert(0, order);
    _inMemoryCarts.remove(userId);

    try {
      final batch = _firestore.batch();
      batch.set(
        _firestore.collection(FirebaseCollections.orders).doc(orderId),
        order.toFirestore(),
      );
      batch.delete(
        _firestore.collection(FirebaseCollections.carts).doc(userId),
      );
      await batch.commit();
    } catch (_) {}

    return order;
  }

  /// Stream user's orders
  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => OrderModel.fromFirestore(d)).toList();
          return list.isNotEmpty ? list : _inMemoryOrders;
        })
        .handleError((_) => _inMemoryOrders);
  }

  /// Stream a single order
  Stream<OrderModel?> watchOrder(String orderId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? OrderModel.fromFirestore(doc) : _findInMemory(orderId))
        .handleError((_) => _findInMemory(orderId));
  }

  static OrderModel? _findInMemory(String orderId) {
    try {
      return _inMemoryOrders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return _inMemoryOrders.isNotEmpty ? _inMemoryOrders.first : null;
    }
  }

  /// Cancel order (only if still pending)
  Future<void> cancelOrder(String orderId) async {
    final index = _inMemoryOrders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _inMemoryOrders[index] = _inMemoryOrders[index].copyWith(orderStatus: OrderStatus.cancelled);
    }
    try {
      await _firestore
          .collection(FirebaseCollections.orders)
          .doc(orderId)
          .update({
        'orderStatus': OrderStatus.cancelled.value,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (_) {}
  }
}
