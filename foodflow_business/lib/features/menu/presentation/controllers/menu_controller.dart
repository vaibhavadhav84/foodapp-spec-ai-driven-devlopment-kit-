import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/menu_repository.dart';
import '../../domain/models/category_model.dart';
import '../../domain/models/product_model.dart';

class MenuManagementController extends GetxController {
  final MenuRepository _menuRepository = MenuRepository();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxString selectedCategoryId = 'all'.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_authController.currentUser, (user) {
      if (user?.businessId != null) {
        _bindStreams(user!.businessId!);
      }
    });

    if (_authController.currentBusinessId != null) {
      _bindStreams(_authController.currentBusinessId!);
    }
  }

  void _bindStreams(String businessId) {
    categories.bindStream(_menuRepository.watchCategories(businessId));
    products.bindStream(_menuRepository.watchProducts(businessId));
  }

  List<ProductModel> get filteredProducts {
    if (selectedCategoryId.value == 'all') {
      return products;
    }
    return products
        .where((p) => p.categoryId == selectedCategoryId.value)
        .toList();
  }

  Future<void> toggleProductStock(ProductModel product) async {
    try {
      final newStatus = !product.isAvailable;
      await _menuRepository.toggleProductAvailability(product.id, newStatus);
      Get.snackbar(
        newStatus ? 'Product Available' : 'Product Out of Stock',
        '${product.name} is now marked as ${newStatus ? "in stock" : "out of stock"}',
        backgroundColor: newStatus ? Colors.green.shade600 : Colors.grey.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> saveProduct(ProductModel product, {bool isNew = false}) async {
    try {
      isLoading.value = true;
      if (isNew) {
        await _menuRepository.addProduct(product);
        Get.snackbar(
          'Product Added',
          '${product.name} added to your menu',
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      } else {
        await _menuRepository.updateProduct(product);
        Get.snackbar(
          'Product Updated',
          '${product.name} updated successfully',
          backgroundColor: Colors.indigo.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
      Get.back();
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _menuRepository.deleteProduct(productId);
      Get.snackbar(
        'Product Deleted',
        'Dish removed from menu',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> addCategory(String name, String description) async {
    final bId = _authController.currentBusinessId;
    if (bId == null) return;
    try {
      await _menuRepository.addCategory(
        businessId: bId,
        name: name,
        description: description,
      );
      Get.snackbar(
        'Category Created',
        'New menu category created',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _menuRepository.deleteCategory(categoryId);
      Get.snackbar(
        'Category Deleted',
        'Category removed',
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }
}
