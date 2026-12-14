import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/business_repository.dart';
import '../../domain/models/business_model.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class BusinessController extends GetxController {
  final BusinessRepository _businessRepository = BusinessRepository();
  final AuthController _authController = Get.find<AuthController>();

  final Rx<BusinessModel?> currentBusiness = Rx<BusinessModel?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Re-bind when user changes
    ever(_authController.currentUser, (user) {
      if (user?.businessId != null && user!.businessId!.isNotEmpty) {
        currentBusiness.bindStream(
          _businessRepository.watchBusiness(user.businessId!),
        );
      } else {
        currentBusiness.value = null;
      }
    });

    if (_authController.currentBusinessId != null) {
      currentBusiness.bindStream(
        _businessRepository.watchBusiness(_authController.currentBusinessId!),
      );
    }
  }

  Future<void> toggleStoreStatus(bool isOpen) async {
    final bId = currentBusiness.value?.id;
    if (bId == null) return;

    try {
      await _businessRepository.updateStoreStatus(bId, isOpen);
      Get.snackbar(
        isOpen ? 'Store Opened' : 'Store Closed',
        isOpen
            ? 'Your store is now accepting customer orders.'
            : 'Your store is marked as closed. No new orders can be placed.',
        backgroundColor: isOpen ? Colors.green.shade600 : Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error updating store status',
        e.toString(),
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  Future<void> updateBusinessProfile({
    required String name,
    required String description,
    required String phone,
    required BusinessAddress address,
    required String openingTime,
    required String closingTime,
  }) async {
    final bId = currentBusiness.value?.id;
    if (bId == null) return;

    try {
      isLoading.value = true;
      await _businessRepository.updateBusinessDetails(
        businessId: bId,
        name: name,
        description: description,
        phone: phone,
        address: address,
        openingTime: openingTime,
        closingTime: closingTime,
      );
      Get.back();
      Get.snackbar(
        'Success',
        'Store settings updated successfully',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        e.toString(),
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
