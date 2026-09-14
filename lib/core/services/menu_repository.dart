import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/menu/domain/models/category_model.dart';
import '../../features/product/domain/models/product_model.dart';
import '../constants/app_strings.dart';
import '../mock/mock_data.dart';

class MenuRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream categories for a business
  Stream<List<CategoryModel>> watchCategories(String businessId) {
    return _firestore
        .collection(FirebaseCollections.categories)
        .where('businessId', isEqualTo: businessId)
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => CategoryModel.fromFirestore(d)).toList();
          if (list.isNotEmpty) return list;
          return MockData.categories.where((c) => c.businessId == businessId).toList();
        })
        .handleError((_) => MockData.categories.where((c) => c.businessId == businessId).toList());
  }

  /// Stream products for a business
  Stream<List<ProductModel>> watchProducts(String businessId) {
    return _firestore
        .collection(FirebaseCollections.products)
        .where('businessId', isEqualTo: businessId)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
          if (list.isNotEmpty) return list;
          return MockData.products.where((p) => p.businessId == businessId).toList();
        })
        .handleError((_) => MockData.products.where((p) => p.businessId == businessId).toList());
  }

  /// Stream featured products across all businesses
  Stream<List<ProductModel>> watchFeaturedProducts() {
    return _firestore
        .collection(FirebaseCollections.products)
        .where('isFeatured', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(20)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
          if (list.isNotEmpty) return list;
          return MockData.products.where((p) => p.isFeatured).toList();
        })
        .handleError((_) => MockData.products.where((p) => p.isFeatured).toList());
  }

  /// Get a single product
  Future<ProductModel?> getProduct(String productId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.products)
          .doc(productId)
          .get();
      if (doc.exists) return ProductModel.fromFirestore(doc);
    } catch (_) {}

    return MockData.products.firstWhereOrNull((p) => p.id == productId) ??
        MockData.products.first;
  }

  /// Search products by name (client-side for MVP)
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final snap = await _firestore
          .collection(FirebaseCollections.products)
          .where('isAvailable', isEqualTo: true)
          .get();

      final list = snap.docs
          .map((d) => ProductModel.fromFirestore(d))
          .where((p) =>
              p.name.toLowerCase().contains(query.toLowerCase()) ||
              p.description.toLowerCase().contains(query.toLowerCase()))
          .toList();

      if (list.isNotEmpty) return list;
    } catch (_) {}

    return MockData.products
        .where((p) =>
            p.name.toLowerCase().contains(query.toLowerCase()) ||
            p.description.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

extension _ListExtMenu<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
