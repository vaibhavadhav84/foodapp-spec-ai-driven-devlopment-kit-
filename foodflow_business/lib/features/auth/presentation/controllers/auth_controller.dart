import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/auth_repository.dart';
import '../../domain/models/user_model.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  bool get isAuthenticated => currentUser.value != null;
  String? get currentBusinessId => currentUser.value?.businessId;

  @override
  void onInit() {
    super.onInit();
    currentUser.bindStream(_authRepository.watchCurrentUser());
  }

  Future<void> signIn(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );
      currentUser.value = user;
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      Get.snackbar(
        'Login Failed',
        errorMessage.value,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> registerBusinessOwner({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String businessName,
    required BusinessType businessType,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final user = await _authRepository.registerBusinessOwner(
        name: name,
        email: email,
        phone: phone,
        password: password,
        businessName: businessName,
        businessType: businessType,
      );
      currentUser.value = user;
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      Get.snackbar(
        'Registration Failed',
        errorMessage.value,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      isLoading.value = true;
      await _authRepository.sendPasswordReset(email);
      Get.snackbar(
        'Reset Email Sent',
        'Check your inbox for password reset instructions',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}
