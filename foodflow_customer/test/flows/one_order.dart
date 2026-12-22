import 'dart:convert';
import 'dart:io';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_customer/core/constants/app_enums.dart';
import 'package:foodflow_customer/core/services/order_repository.dart';
import 'package:foodflow_customer/features/cart/domain/models/cart_model.dart';

void main() {
  test('customer checks out exactly one item', () async {
    final db = FakeFirebaseFirestore();
    final repo = OrderRepository(firestore: db);
    final cart = CartModel(
      userId: Platform.environment['BUYER_ID']!,
      businessId: Platform.environment['STORE_ID']!,
      items: const [
        CartItem(
          productId: 'bun',
          name: 'Bun',
          basePrice: 20,
          selectedOptions: [],
          quantity: 1,
          specialInstructions: '',
        ),
      ],
      updatedAt: DateTime(2026),
    );
    await db.collection('businesses').doc(cart.businessId).set({
      'status': 'active',
      'isOpen': true,
    });
    await repo.saveCart(cart);
    final order = await repo.placeOrder(
      userId: cart.userId,
      cart: cart,
      orderType: OrderType.pickup,
      paymentMethod: PaymentMethod.cash,
    );
    expect((await repo.watchUserOrders(cart.userId).first).single.id, order.id);
    expect(await repo.watchCart(cart.userId).first, isNull);
    final data = order.toFirestore()
      ..remove('createdAt')
      ..remove('updatedAt');
    File(
      Platform.environment['ORDER_FILE']!,
    ).writeAsStringSync(jsonEncode({'id': order.id, 'data': data}));
  });
}
