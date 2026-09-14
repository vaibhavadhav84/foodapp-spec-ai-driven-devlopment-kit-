import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../features/cart/domain/models/cart_model.dart';
import '../constants/app_strings.dart';
import '../constants/app_enums.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  /// Get or create cart for user
  Stream<CartModel?> watchCart(String userId) {
    return _firestore
        .collection(FirebaseCollections.carts)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? CartModel.fromFirestore(doc) : null);
  }

  /// Save cart to Firestore
  Future<void> saveCart(CartModel cart) async {
    await _firestore
        .collection(FirebaseCollections.carts)
        .doc(cart.userId)
        .set(cart.toFirestore(), SetOptions(merge: true));
  }

  /// Clear cart
  Future<void> clearCart(String userId) async {
    await _firestore
        .collection(FirebaseCollections.carts)
        .doc(userId)
        .delete();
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
    final orderNumber = '#${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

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
      paymentStatus: PaymentStatus.pending,
      orderStatus: OrderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Write order and clear cart atomically
    final batch = _firestore.batch();

    batch.set(
      _firestore.collection(FirebaseCollections.orders).doc(orderId),
      order.toFirestore(),
    );

    batch.delete(
      _firestore.collection(FirebaseCollections.carts).doc(userId),
    );

    await batch.commit();

    return order;
  }

  /// Stream user's orders
  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => OrderModel.fromFirestore(d)).toList());
  }

  /// Stream a single order
  Stream<OrderModel?> watchOrder(String orderId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? OrderModel.fromFirestore(doc) : null);
  }

  /// Cancel order (only if still pending)
  Future<void> cancelOrder(String orderId) async {
    await _firestore
        .collection(FirebaseCollections.orders)
        .doc(orderId)
        .update({
      'orderStatus': OrderStatus.cancelled.value,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
