import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/menu/domain/models/category_model.dart';
import '../../features/product/domain/models/product_model.dart';
import '../constants/app_strings.dart';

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
        .map((snap) =>
            snap.docs.map((d) => CategoryModel.fromFirestore(d)).toList());
  }

  /// Stream products for a business
  Stream<List<ProductModel>> watchProducts(String businessId) {
    return _firestore
        .collection(FirebaseCollections.products)
        .where('businessId', isEqualTo: businessId)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ProductModel.fromFirestore(d)).toList());
  }

  /// Stream featured products across all businesses
  Stream<List<ProductModel>> watchFeaturedProducts() {
    return _firestore
        .collection(FirebaseCollections.products)
        .where('isFeatured', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(20)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ProductModel.fromFirestore(d)).toList());
  }

  /// Get a single product
  Future<ProductModel?> getProduct(String productId) async {
    final doc = await _firestore
        .collection(FirebaseCollections.products)
        .doc(productId)
        .get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc);
  }

  /// Search products by name (client-side for MVP)
  Future<List<ProductModel>> searchProducts(String query) async {
    final snap = await _firestore
        .collection(FirebaseCollections.products)
        .where('isAvailable', isEqualTo: true)
        .get();

    return snap.docs
        .map((d) => ProductModel.fromFirestore(d))
        .where((p) =>
            p.name.toLowerCase().contains(query.toLowerCase()) ||
            p.description.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
