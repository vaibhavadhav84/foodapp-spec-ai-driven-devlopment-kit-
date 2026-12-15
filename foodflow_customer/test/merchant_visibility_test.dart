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
      final loaded = Completer<void>();
      final hidden = Completer<void>();
      final subscription = menu.watchCatalog().listen((catalog) {
        if (!loaded.isCompleted && catalog.$2.isNotEmpty) {
          expect(catalog.$1.map((store) => store.id), ['active']);
          expect(catalog.$2.map((product) => product.id), ['active']);
          loaded.complete();
        } else if (loaded.isCompleted &&
            catalog.$1.isEmpty &&
            !hidden.isCompleted) {
          expect(catalog.$2, isEmpty);
          hidden.complete();
        }
      });
      addTearDown(subscription.cancel);
      await loaded.future;
      final featured = await menu.watchFeaturedProducts().firstWhere(
        (products) => products.isNotEmpty,
      );
      expect(featured.map((product) => product.id), ['active']);
      await stores.doc('active').update({'status': 'suspended'});
      await hidden.future;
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

  test('a denied checkout never returns a confirmation', () async {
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
      final saved = (await db.collection('orders').doc(order.id).get()).data()!;
      expect(saved['orderStatus'], 'pending');
      expect(saved['businessId'], cart.businessId);
      await expectLater(
        repo.placeOrder(
          userId: cart.userId,
          cart: cart,
          orderType: OrderType.pickup,
          paymentMethod: PaymentMethod.cash,
        ),
        throwsA(CheckoutFailure.cartChanged),
      );
      expect((await db.collection('orders').get()).docs, hasLength(1));
      expect(saved['paymentStatus'], 'pending');
      expect(
        (await db.collection('carts').doc(cart.userId).get()).exists,
        false,
      );
    },
  );

  test('a newer cart cannot be consumed by stale checkout', () async {
    final db = FakeFirebaseFirestore();
    final repo = OrderRepository(firestore: db);
    await db.collection('businesses').doc(cart.businessId).set({
      'status': 'active',
      'isOpen': true,
    });
    final revised = CartModel(
      userId: cart.userId,
      businessId: cart.businessId,
      items: [cart.items.first.copyWith(quantity: 3)],
      updatedAt: cart.updatedAt.add(const Duration(seconds: 1)),
    );
    await repo.saveCart(revised);
    await expectLater(
      repo.placeOrder(
        userId: cart.userId,
        cart: cart,
        orderType: OrderType.pickup,
        paymentMethod: PaymentMethod.cash,
      ),
      throwsA(CheckoutFailure.cartChanged),
    );
    expect((await db.collection('orders').get()).docs, isEmpty);
    expect((await repo.watchCart(cart.userId).first)?.itemCount, 3);
  });

  for (final status in ['pending', 'active', 'suspended', 'rejected']) {
    test('an unavailable $status store preserves the submitted cart', () async {
      final db = FakeFirebaseFirestore();
      final repo = OrderRepository(firestore: db);
      await db.collection('businesses').doc(cart.businessId).set({
        'status': status,
        'isOpen': status != 'active',
      });
      await repo.saveCart(cart);
      await expectLater(
        repo.placeOrder(
          userId: cart.userId,
          cart: cart,
          orderType: OrderType.pickup,
          paymentMethod: PaymentMethod.cash,
        ),
        throwsA(CheckoutFailure.storeUnavailable),
      );
      expect((await db.collection('orders').get()).docs, isEmpty);
      expect((await repo.watchCart(cart.userId).first)?.itemCount, 1);
    });
  }
}
