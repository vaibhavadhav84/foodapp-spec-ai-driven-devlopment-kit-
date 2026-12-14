import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/category_model.dart';
import '../domain/models/product_model.dart';

import '../../../core/mock/mock_data.dart';

class MenuRepository {
  final FirebaseFirestore _firestore;

  MenuRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Categories
  Stream<List<CategoryModel>> watchCategories(String businessId) {
    return _firestore
        .collection(FirebaseCollections.categories)
        .where('businessId', isEqualTo: businessId)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => CategoryModel.fromFirestore(doc))
              .toList();
          return list.isNotEmpty ? list : MockData.categories;
        })
        .handleError((_) => MockData.categories);
  }

  Future<void> addCategory({
    required String businessId,
    required String name,
    required String description,
  }) async {
    final now = DateTime.now();
    await _firestore.collection(FirebaseCollections.categories).add({
      'businessId': businessId,
      'name': name.trim(),
      'description': description.trim(),
      'image': null,
      'sortOrder': 0,
      'isActive': true,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _firestore
        .collection(FirebaseCollections.categories)
        .doc(category.id)
        .update({
      'name': category.name,
      'description': category.description,
      'sortOrder': category.sortOrder,
      'isActive': category.isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCategory(String categoryId) async {
    await _firestore
        .collection(FirebaseCollections.categories)
        .doc(categoryId)
        .delete();
  }

  // Products
  Stream<List<ProductModel>> watchProducts(String businessId, {String? categoryId}) {
    Query query = _firestore
        .collection(FirebaseCollections.products)
        .where('businessId', isEqualTo: businessId);

    if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
      if (list.isNotEmpty) return list;
      if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
        return MockData.products.where((p) => p.categoryId == categoryId).toList();
      }
      return MockData.products;
    }).handleError((_) {
      if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
        return MockData.products.where((p) => p.categoryId == categoryId).toList();
      }
      return MockData.products;
    });
  }

  Future<void> addProduct(ProductModel product) async {
    final docRef = _firestore.collection(FirebaseCollections.products).doc();
    await docRef.set(product.toFirestore());
  }

  Future<void> updateProduct(ProductModel product) async {
    await _firestore
        .collection(FirebaseCollections.products)
        .doc(product.id)
        .update({
      'categoryId': product.categoryId,
      'name': product.name,
      'description': product.description,
      'image': product.image,
      'price': product.price,
      'isAvailable': product.isAvailable,
      'isFeatured': product.isFeatured,
      'options': product.options.map((o) => o.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleProductAvailability(String productId, bool isAvailable) async {
    await _firestore
        .collection(FirebaseCollections.products)
        .doc(productId)
        .update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore
        .collection(FirebaseCollections.products)
        .doc(productId)
        .delete();
  }
}
