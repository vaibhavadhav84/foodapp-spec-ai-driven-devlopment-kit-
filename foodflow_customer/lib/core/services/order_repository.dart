import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../features/cart/domain/models/cart_model.dart';
import '../constants/app_strings.dart';
import '../constants/app_enums.dart';

class OrderRepository {
  OrderRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();
  Stream<CartModel?> watchCart(String userId) => _firestore
      .collection(FirebaseCollections.carts)
      .doc(userId)
      .snapshots()
      .map((doc) => doc.exists ? CartModel.fromFirestore(doc) : null);

  Future<void> saveCart(CartModel cart) => _firestore
      .collection(FirebaseCollections.carts)
      .doc(cart.userId)
      .set(cart.toFirestore(), SetOptions(merge: true));

  Future<void> clearCart(String userId) =>
      _firestore.collection(FirebaseCollections.carts).doc(userId).delete();

  /// Place an order
  Future<OrderModel> placeOrder({
    required String userId,
    required CartModel cart,
    required OrderType orderType,
    required PaymentMethod paymentMethod,
    double discount = 0,
  }) async {
    final orderId = _uuid.v4();
    final orderNumber =
        '#FF-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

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

    final batch = _firestore.batch();
    batch.set(
      _firestore.collection(FirebaseCollections.orders).doc(orderId),
      order.toFirestore(),
    );
    batch.delete(_firestore.collection(FirebaseCollections.carts).doc(userId));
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
        .map((snap) => snap.docs.map(OrderModel.fromFirestore).toList());
  }

  Stream<OrderModel?> watchOrder(String orderId) => _firestore
      .collection(FirebaseCollections.orders)
      .doc(orderId)
      .snapshots()
      .map((doc) => doc.exists ? OrderModel.fromFirestore(doc) : null);

  Future<void> cancelOrder(String orderId) =>
      _firestore.collection(FirebaseCollections.orders).doc(orderId).update({
        'orderStatus': OrderStatus.cancelled.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
