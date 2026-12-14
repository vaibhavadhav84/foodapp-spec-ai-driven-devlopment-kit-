import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_customer/core/constants/app_enums.dart';
import 'package:foodflow_customer/core/services/menu_repository.dart';
import 'package:foodflow_customer/core/services/order_repository.dart';
import 'package:foodflow_customer/features/business/data/business_repository.dart';
import 'package:foodflow_customer/features/cart/domain/models/cart_model.dart';

void main() {
  test(
    'search and featured menus follow active stores as approval changes',
    () async {
      final db = FakeFirebaseFirestore();
      final menu = MenuRepository(firestore: db);
      final stores = db.collection('businesses');
      for (final status in ['pending', 'active', 'rejected', 'suspended']) {
        await stores.doc(status).set({'status': status});
        await db.collection('products').doc(status).set({
          'businessId': status,
          'isAvailable': true,
          'isFeatured': true,
        });
      }
      final entries = StreamIterator(menu.watchCatalog());
      addTearDown(entries.cancel);
      expect(await entries.moveNext(), true);
      expect(entries.current.$1.map((store) => store.id), ['active']);
      expect(await entries.moveNext(), true);
      expect(entries.current.$2.map((product) => product.id), ['active']);
      final featured = await menu.watchFeaturedProducts().firstWhere(
        (products) => products.isNotEmpty,
      );
      expect(featured.map((product) => product.id), ['active']);

      await stores.doc('active').update({'status': 'suspended'});
      expect(await entries.moveNext(), true);
      expect(entries.current.$1, isEmpty);
      expect(entries.current.$2, isEmpty);
    },
  );

  test(
    'direct store and product results disappear after the store is suspended',
    () async {
      final db = FakeFirebaseFirestore();
      final businesses = BusinessRepository(firestore: db);
      final menu = MenuRepository(firestore: db);
      final store = db.collection('businesses').doc('bakery');
      await store.set({'status': 'active'});
      await db.collection('products').doc('bun').set({
        'businessId': store.id,
        'isAvailable': true,
      });
      final product = StreamIterator(menu.watchProduct('bun'));
      addTearDown(product.cancel);
      while (await product.moveNext()) {
        if (product.current != null) break;
      }
      expect(product.current?.id, 'bun');
      await store.update({'status': 'suspended'});
      expect(await product.moveNext(), true);
      expect(product.current, isNull);
      expect(await businesses.watchBusiness('bakery').first, isNull);
      expect(await menu.watchProduct('missing').first, isNull);
    },
  );

  final cart = CartModel(
    userId: 'buyer',
    businessId: 'store',
    items: [],
    updatedAt: DateTime(2026),
  );

  test('a failed order write never returns a confirmation', () async {
    final db = FakeFirebaseFirestore(
      securityRules: '''
      service cloud.firestore {
        match /databases/{database}/documents {
          match /orders/{orderId} { allow write: if false; }
        }
      }
    ''',
    );
    final repo = OrderRepository(firestore: db);
    await expectLater(
      repo.placeOrder(
        userId: cart.userId,
        cart: cart,
        orderType: OrderType.pickup,
        paymentMethod: PaymentMethod.cash,
      ),
      throwsA(isA<Exception>()),
    );
  });

  test(
    'a persisted order enters the merchant queue with payment pending',
    () async {
      final db = FakeFirebaseFirestore();
      final repo = OrderRepository(firestore: db);
      await repo.saveCart(cart);
      final order = await repo.placeOrder(
        userId: cart.userId,
        cart: cart,
        orderType: OrderType.pickup,
        paymentMethod: PaymentMethod.cash,
      );
      final saved = (await db.collection('orders').doc(order.id).get()).data()!;
      expect(saved['orderStatus'], 'pending');
      expect(saved['paymentStatus'], 'pending');
      expect(
        (await db.collection('carts').doc(cart.userId).get()).exists,
        false,
      );
    },
  );
}
