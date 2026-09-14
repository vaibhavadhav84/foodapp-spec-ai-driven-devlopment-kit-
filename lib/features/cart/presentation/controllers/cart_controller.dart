import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/models/cart_model.dart';
import '../../../../core/services/order_repository.dart';

import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../features/product/domain/models/product_model.dart';
import '../../../../core/routes/app_routes.dart';

class CartController extends GetxController {
  final OrderRepository _repo = OrderRepository();

  final Rx<CartModel?> cart = Rx<CartModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  AuthController get _auth => Get.find<AuthController>();

  @override
  void onInit() {
    super.onInit();
    ever(_auth.user, (_) => _bindCart());
    _bindCart();
  }

  void _bindCart() {
    final uid = _auth.currentUser?.id;
    if (uid == null) return;
    _repo.watchCart(uid).listen((c) => cart.value = c);
  }

  CartModel? get currentCart => cart.value;
  bool get isEmpty => cart.value?.isEmpty ?? true;
  int get itemCount => cart.value?.itemCount ?? 0;
  double get subtotal => cart.value?.subtotal ?? 0;

  /// Add item to cart — clears cart if different business
  Future<void> addItem({
    required ProductModel product,
    required List<SelectedOption> selectedOptions,
    required int quantity,
    required String specialInstructions,
  }) async {
    final uid = _auth.currentUser?.id;
    if (uid == null) {
      Get.toNamed(AppRoutes.login);
      return;
    }

    // If cart has items from a different business, prompt to clear
    if (currentCart != null &&
        !currentCart!.isEmpty &&
        currentCart!.businessId != product.businessId) {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Start new order?'),
          content: const Text(
            'Your cart has items from another restaurant. Adding this item will clear your current cart.',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Clear & Add'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await _repo.clearCart(uid);
    }

    final existingItems = List<CartItem>.from(currentCart?.items ?? []);

    // Check if same product+options already in cart
    final existingIndex = existingItems.indexWhere(
      (i) =>
          i.productId == product.id &&
          _optionsMatch(i.selectedOptions, selectedOptions),
    );

    if (existingIndex >= 0) {
      existingItems[existingIndex] = existingItems[existingIndex].copyWith(
        quantity: existingItems[existingIndex].quantity + quantity,
      );
    } else {
      existingItems.add(
        CartItem(
          productId: product.id,
          name: product.name,
          image: product.image,
          basePrice: product.price,
          selectedOptions: selectedOptions,
          quantity: quantity,
          specialInstructions: specialInstructions,
        ),
      );
    }

    final updatedCart = CartModel(
      userId: uid,
      businessId: product.businessId,
      items: existingItems,
      updatedAt: DateTime.now(),
    );

    await _repo.saveCart(updatedCart);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final uid = _auth.currentUser?.id;
    if (uid == null || currentCart == null) return;

    final items = List<CartItem>.from(currentCart!.items);
    final index = items.indexWhere((i) => i.productId == productId);
    if (index < 0) return;

    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: quantity);
    }

    if (items.isEmpty) {
      await _repo.clearCart(uid);
      return;
    }

    final updatedCart = CartModel(
      userId: uid,
      businessId: currentCart!.businessId,
      items: items,
      updatedAt: DateTime.now(),
    );
    await _repo.saveCart(updatedCart);
  }

  Future<void> removeItem(String productId) async {
    await updateQuantity(productId, 0);
  }

  Future<void> clearCart() async {
    final uid = _auth.currentUser?.id;
    if (uid == null) return;
    await _repo.clearCart(uid);
  }

  bool _optionsMatch(List<SelectedOption> a, List<SelectedOption> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].choiceId != b[i].choiceId) return false;
    }
    return true;
  }
}
