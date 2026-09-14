import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore;

  OrderRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<OrderModel>> watchBusinessOrders(String businessId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .where('businessId', isEqualTo: businessId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  Stream<List<OrderModel>> watchActiveOrders(String businessId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .where('businessId', isEqualTo: businessId)
        .where('orderStatus', whereIn: [
          OrderStatus.pending.value,
          OrderStatus.accepted.value,
          OrderStatus.preparing.value,
          OrderStatus.ready.value,
        ])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? rejectionReason,
  }) async {
    final Map<String, dynamic> updateData = {
      'orderStatus': newStatus.value,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (newStatus == OrderStatus.rejected && rejectionReason != null) {
      updateData['rejectionReason'] = rejectionReason;
    }

    if (newStatus == OrderStatus.completed) {
      updateData['paymentStatus'] = PaymentStatus.paid.value;
    }

    await _firestore
        .collection(FirebaseCollections.orders)
        .doc(orderId)
        .update(updateData);
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final doc =
        await _firestore.collection(FirebaseCollections.orders).doc(orderId).get();
    if (!doc.exists) return null;
    return OrderModel.fromFirestore(doc);
  }
}
