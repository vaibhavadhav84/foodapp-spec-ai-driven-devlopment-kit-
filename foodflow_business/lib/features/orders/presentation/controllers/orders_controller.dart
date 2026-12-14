import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/order_repository.dart';
import '../../domain/models/order_model.dart';

class OrdersController extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<OrderModel> allOrders = <OrderModel>[].obs;
  final RxInt selectedTabIndex = 0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_authController.currentUser, (user) {
      if (user?.businessId != null) {
        allOrders.bindStream(
          _orderRepository.watchBusinessOrders(user!.businessId!),
        );
      }
    });

    if (_authController.currentBusinessId != null) {
      allOrders.bindStream(
        _orderRepository.watchBusinessOrders(_authController.currentBusinessId!),
      );
    }
  }

  List<OrderModel> get pendingOrders =>
      allOrders.where((o) => o.orderStatus == OrderStatus.pending).toList();

  List<OrderModel> get preparingOrders => allOrders
      .where((o) =>
          o.orderStatus == OrderStatus.accepted ||
          o.orderStatus == OrderStatus.preparing)
      .toList();

  List<OrderModel> get readyOrders =>
      allOrders.where((o) => o.orderStatus == OrderStatus.ready).toList();

  List<OrderModel> get historyOrders =>
      allOrders.where((o) => o.orderStatus.isTerminal).toList();

  List<OrderModel> get filteredOrders {
    switch (selectedTabIndex.value) {
      case 0:
        return pendingOrders;
      case 1:
        return preparingOrders;
      case 2:
        return readyOrders;
      case 3:
        return historyOrders;
      default:
        return pendingOrders;
    }
  }

  int get newOrdersCount => pendingOrders.length;
  int get activeOrdersCount => pendingOrders.length + preparingOrders.length + readyOrders.length;

  Future<void> acceptOrder(String orderId) async {
    try {
      await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: OrderStatus.accepted,
      );
      Get.snackbar(
        'Order Accepted',
        'Order moved to preparing queue',
        backgroundColor: Colors.indigo.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  Future<void> startPreparingOrder(String orderId) async {
    try {
      await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: OrderStatus.preparing,
      );
      Get.snackbar(
        'Preparation Started',
        'Customer notified that food is being prepared',
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  Future<void> markOrderReady(String orderId) async {
    try {
      await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: OrderStatus.ready,
      );
      Get.snackbar(
        'Order Ready',
        'Customer notified to pick up their order',
        backgroundColor: Colors.teal.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  Future<void> completeOrder(String orderId) async {
    try {
      await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: OrderStatus.completed,
      );
      Get.snackbar(
        'Order Completed',
        'Order marked as delivered/collected',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  Future<void> rejectOrder(String orderId, String reason) async {
    try {
      await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: OrderStatus.rejected,
        rejectionReason: reason,
      );
      Get.snackbar(
        'Order Rejected',
        'Customer notified with reason: $reason',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  void _showErrorSnackbar(String error) {
    Get.snackbar(
      'Action Failed',
      error,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }
}
