import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_business/core/constants/app_enums.dart';
import 'package:foodflow_business/features/analytics/data/analytics_repository.dart';
import 'package:foodflow_business/features/auth/data/auth_repository.dart';
import 'package:foodflow_business/features/auth/domain/models/merchant_session.dart';
import 'package:foodflow_business/features/auth/presentation/controllers/auth_controller.dart';
import 'package:foodflow_business/features/menu/data/menu_repository.dart';
import 'package:foodflow_business/features/orders/data/order_repository.dart';
import 'package:rxdart/rxdart.dart';

class _Owner extends Fake implements User {
  _Owner(this.uid);

  @override
  final String uid;
  @override
  String get email => '$uid@example.invalid';
}

class _Auth extends Fake implements FirebaseAuth {
  final accounts = BehaviorSubject<User?>.seeded(null);

  @override
  User? get currentUser => accounts.value;

  @override
  Stream<User?> authStateChanges() => accounts.stream;
}

void main() {
  late FakeFirebaseFirestore db;
  late _Auth auth;
  late AuthRepository repository;

  setUp(() {
    db = FakeFirebaseFirestore();
    auth = _Auth();
    repository = AuthRepository(auth: auth, firestore: db);
    addTearDown(auth.accounts.close);
  });

  Future<void> apply(_Owner owner) => repository.registerBusinessOwner(
    name: 'Sam',
    email: owner.email,
    phone: '5551234',
    password: '',
    businessName: 'Corner Bakery',
    businessType: BusinessType.cafe,
  );

  Future<MerchantSession> currentSession() => repository
      .watchSession()
      .firstWhere((session) => session.access != MerchantAccess.loading);

  test(
    'an interrupted signup can finish once and return to the saved decision',
    () async {
      final owner = _Owner('first');
      auth.accounts.add(owner);
      expect((await currentSession()).access, MerchantAccess.incomplete);
      await apply(owner);
      await apply(owner);
      final stores = await db.collection('businesses').get();
      expect(stores.docs, hasLength(1));
      expect(stores.docs.single.data()['phone'], isEmpty);
      expect(stores.docs.single.data()['isOpen'], isFalse);
      expect((await currentSession()).access, MerchantAccess.pending);
      await db.collection('merchantReviews').doc(owner.uid).set({
        'rejectionReason': 'Confirm address',
      });
      await stores.docs.single.reference.update({'status': 'rejected'});
      expect((await currentSession()).reason, 'Confirm address');
    },
  );

  test('a customer cannot resume registration as an owner', () async {
    await db.collection('customers').doc('buyer').set({'role': 'customer'});
    auth.accounts.add(_Owner('buyer'));
    expect((await currentSession()).access, MerchantAccess.unauthorized);
  });

  test('only the linked owner may manage an approved legacy store', () async {
    auth.accounts.add(_Owner('owner'));
    final store = db.collection('businesses').doc('legacy');
    final profile = db.collection('businessOwners').doc('owner');
    await profile.set({'role': 'business_owner', 'businessId': store.id});
    await store.set({'ownerId': 'someone-else', 'status': 'active'});
    expect((await currentSession()).access, MerchantAccess.unauthorized);
    await store.update({'ownerId': 'owner'});
    expect((await currentSession()).activeBusinessId, store.id);
    await store.update({'status': 'suspended'});
    expect((await currentSession()).activeBusinessId, isNull);
    await profile.update({'role': 'business_staff'});
    await store.update({'status': 'active'});
    expect((await currentSession()).activeBusinessId, isNull);
  });

  test(
    'empty live orders, menu and sales belong only to the new store',
    () async {
      final menu = MenuRepository(firestore: db);
      final orders = OrderRepository(firestore: db);
      expect(await menu.watchCategories('new').first, isEmpty);
      expect(await menu.watchProducts('new').first, isEmpty);
      expect(await orders.watchBusinessOrders('new').first, isEmpty);
      expect(await orders.watchActiveOrders('new').first, isEmpty);
      final summary = await AnalyticsRepository(
        firestore: db,
      ).watchAnalytics('new').first;
      expect(summary.todayRevenue, 0);
      expect(summary.weeklyOrders, 0);
      expect(summary.topSellingItems, isEmpty);
    },
  );

  test(
    'a lost read clears the previous workspace until access is rechecked',
    () async {
      final owner = _Owner('first');
      auth.accounts.add(owner);
      await apply(owner);
      await db.collection('businesses').doc(owner.uid).update({
        'status': 'active',
      });
      final controller = AuthController(repository: repository);
      controller.onInit();
      addTearDown(controller.onClose);
      final records = StreamController<String>.broadcast();
      addTearDown(records.close);
      final values = <String>[];
      final subscription = controller
          .watchApprovedStore((_) => records.stream, '')
          .listen(values.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      records.add('private');
      await pumpEventQueue();
      expect(values.last, 'private');
      records.addError(StateError('Access interrupted'));
      await pumpEventQueue();
      expect(values.last, isEmpty);
      expect(controller.session.value.access, MerchantAccess.unavailable);
      await controller.retry();
      await pumpEventQueue();
      expect(controller.currentBusinessId, owner.uid);
      expect(records.hasListener, isTrue);
    },
  );

  test(
    'switching accounts clears private data and cancels the old store stream',
    () async {
      final owner = _Owner('first');
      auth.accounts.add(owner);
      await apply(owner);
      final store = db.collection('businesses').doc(owner.uid);
      await store.update({'status': 'active'});
      final controller = AuthController(repository: repository);
      controller.onInit();
      addTearDown(controller.onClose);
      final privateRecords = BehaviorSubject<String>.seeded('first store');
      addTearDown(privateRecords.close);
      final values = <String>[];
      final subscription = controller
          .watchApprovedStore((_) => privateRecords.stream, '')
          .listen(values.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(values.last, 'first store');
      auth.accounts.add(_Owner('next'));
      await pumpEventQueue();
      expect(controller.session.value.access, MerchantAccess.incomplete);
      expect(privateRecords.hasListener, isFalse);
      expect(values.last, isEmpty);
      auth.accounts.add(null);
      await pumpEventQueue();
      expect(controller.session.value.access, MerchantAccess.signedOut);
    },
  );
}
