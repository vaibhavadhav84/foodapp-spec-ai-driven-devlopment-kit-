import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';

import '../../features/business/data/business_repository.dart';
import '../../features/business/domain/models/business_model.dart';
import '../../features/menu/domain/models/category_model.dart';
import '../../features/product/domain/models/product_model.dart';
import '../constants/app_strings.dart';

class MenuRepository {
  MenuRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _businesses = BusinessRepository(firestore: firestore);

  final FirebaseFirestore _firestore;
  final BusinessRepository _businesses;

  Stream<List<CategoryModel>> watchCategories(String businessId) => _firestore
      .collection(FirebaseCollections.categories)
      .where('businessId', isEqualTo: businessId)
      .where('isActive', isEqualTo: true)
      .snapshots(includeMetadataChanges: true)
      .map((snapshot) {
        if (snapshot.metadata.isFromCache ||
            snapshot.metadata.hasPendingWrites) {
          return <CategoryModel>[];
        }
        return snapshot.docs.map(CategoryModel.fromFirestore).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      });

  Stream<List<ProductModel>> watchProducts(
    String businessId, {
    bool featured = false,
  }) {
    var query = _firestore
        .collection(FirebaseCollections.products)
        .where('businessId', isEqualTo: businessId)
        .where('isAvailable', isEqualTo: true);
    if (featured) query = query.where('isFeatured', isEqualTo: true).limit(20);
    return query.snapshots(includeMetadataChanges: true).map((snapshot) {
      if (snapshot.metadata.isFromCache || snapshot.metadata.hasPendingWrites) {
        return <ProductModel>[];
      }
      return snapshot.docs.map(ProductModel.fromFirestore).toList();
    });
  }

  // A directory-wide product query cannot satisfy the per-store visibility
  // rule. Subscribe only to known active stores and replace the subscriptions
  // when approval changes.
  Stream<(List<BusinessModel>, List<ProductModel>)> watchCatalog({
    bool featured = false,
  }) {
    return _businesses.watchActiveBusinesses().switchMap((stores) {
      final empty = (stores, <ProductModel>[]);
      if (stores.isEmpty) return Stream.value(empty);
      return Rx.combineLatestList(
            stores.map((store) => watchProducts(store.id, featured: featured)),
          )
          .map((lists) => (stores, lists.expand((list) => list).toList()))
          .startWith(empty);
    });
  }

  Stream<List<ProductModel>> watchFeaturedProducts() => watchCatalog(
    featured: true,
  ).map((catalog) => catalog.$2.take(20).toList());

  Stream<ProductModel?> watchProduct(String id) {
    if (id.isEmpty) return Stream.value(null);
    return _firestore
        .collection(FirebaseCollections.products)
        .doc(id)
        .snapshots(includeMetadataChanges: true)
        .switchMap((snapshot) {
          if (!snapshot.exists ||
              snapshot.metadata.isFromCache ||
              snapshot.metadata.hasPendingWrites ||
              snapshot.data()?['isAvailable'] != true) {
            return Stream<ProductModel?>.value(null);
          }
          final product = ProductModel.fromFirestore(snapshot);
          return _businesses
              .watchBusiness(product.businessId)
              .map((store) => store == null ? null : product)
              .startWith(null);
        });
  }
}
