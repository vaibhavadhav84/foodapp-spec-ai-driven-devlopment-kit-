import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_business/core/constants/app_enums.dart';
import 'package:foodflow_business/features/orders/data/order_repository.dart';

void main() {
  test('merchant sees and accepts the same unpaid order', () async {
    final file = File(Platform.environment['ORDER_FILE']!);
    final input = jsonDecode(file.readAsStringSync());
    final db = FakeFirebaseFirestore();
    final repo = OrderRepository(firestore: db);
    final data = input['data'] as Map<String, dynamic>;
    for (final key in ['createdAt', 'updatedAt']) {
      data[key] = Timestamp.fromMillisecondsSinceEpoch(data[key] as int);
    }
    await db.collection('orders').doc(input['id'] as String).set(data);
    final order =
        (await repo.watchActiveOrders(Platform.environment['STORE_ID']!).first)
            .single;
    expect(order.id, input['id']);
    expect(order.items.single.name, 'Bun');
    expect(order.items.single.quantity, 1);
    await repo.updateOrderStatus(
      orderId: order.id,
      newStatus: OrderStatus.accepted,
    );
    final updated = (await repo.getOrderById(order.id))!;
    expect(updated.paymentStatus, PaymentStatus.pending);
    file.writeAsStringSync(
      jsonEncode({'orderStatus': updated.orderStatus.value}),
    );
  });
}
