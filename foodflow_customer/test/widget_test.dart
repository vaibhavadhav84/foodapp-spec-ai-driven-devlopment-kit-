import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_customer/core/services/order_repository.dart';
import 'package:foodflow_customer/features/auth/data/auth_repository.dart';
import 'package:foodflow_customer/features/auth/presentation/controllers/auth_controller.dart';
import 'package:foodflow_customer/features/cart/presentation/controllers/cart_controller.dart';
import 'package:get/get.dart';

class _Account extends Fake implements User {
  _Account(this.uid);
  @override
  final String uid;
}

class _Auth extends Fake implements FirebaseAuth {
  final accounts = StreamController<User?>.broadcast();

  @override
  Stream<User?> authStateChanges() => accounts.stream;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    throw FirebaseAuthException(code: 'invalid-credential');
  }
}

void main() {
  test('invalid credentials never open a demo account', () async {
    final auth = _Auth();
    addTearDown(auth.accounts.close);
    final repository = AuthRepository(
      auth: auth,
      firestore: FakeFirebaseFirestore(),
    );
    for (final email in ['demo@foodflow.com', 'buyer@example.com']) {
      await expectLater(
        repository.signIn(email: email, password: 'invalid'),
        throwsA(isA<FirebaseAuthException>()),
      );
    }
  });

  test('customer sessions require an explicit customer profile', () async {
    final db = FakeFirebaseFirestore();
    final auth = _Auth();
    addTearDown(auth.accounts.close);
    final repository = AuthRepository(auth: auth, firestore: db);
    await db.collection('businessOwners').doc('owner').set({'role': 'business_owner'});
    expect(await repository.userStream('owner').first, isNull);
    await db.collection('customers').doc('owner').set({'name': 'No role'});
    expect(await repository.userStream('owner').first, isNull);
  });

  test(
    'sign-out and account changes discard stale profile and cart updates',
    () async {
      final auth = _Auth();
      final db = FakeFirebaseFirestore();
      final controller = Get.put(
        AuthController(
          repository: AuthRepository(auth: auth, firestore: db),
        ),
      );
      final cart = Get.put(
        CartController(repository: OrderRepository(firestore: db)),
      );
      addTearDown(() async {
        await Get.deleteAll(force: true);
        await auth.accounts.close();
      });
      for (final id in ['alice', 'bob']) {
        await db.collection('customers').doc(id).set({'name': id, 'role': 'customer'});
        await db.collection('carts').doc(id).set({'businessId': id});
      }
      final aliceCart = cart.cart.stream.firstWhere(
        (entry) => entry?.userId == 'alice',
      );
      auth.accounts.add(_Account('alice'));
      await aliceCart;
      expect(controller.currentUser?.id, 'alice');
      final signedOut = cart.cart.stream.firstWhere((entry) => entry == null);
      auth.accounts.add(null);
      await signedOut;
      expect(controller.currentUser, isNull);
      expect(cart.currentCart, isNull);

      final bobCart = cart.cart.stream.firstWhere(
        (entry) => entry?.userId == 'bob',
      );
      auth.accounts.add(_Account('bob'));
      await bobCart;
      await db.collection('customers').doc('alice').update({'name': 'changed'});
      await db.collection('carts').doc('alice').update({
        'businessId': 'changed',
      });
      await pumpEventQueue();
      expect(controller.currentUser?.id, 'bob');
      expect(cart.currentCart?.businessId, 'bob');
    },
  );
}
