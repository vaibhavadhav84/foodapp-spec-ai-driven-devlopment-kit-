import 'dart:async';
import 'package:get/get.dart';
import 'package:rxdart/rxdart.dart' show SwitchMapExtension, StartWithExtension;
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/auth_repository.dart';
import '../../domain/models/user_model.dart';
import '../../../../core/routes/app_routes.dart';

class AuthController extends GetxController {
  AuthController({AuthRepository? repository})
    : _repo = repository ?? AuthRepository();

  final AuthRepository _repo;
  late final StreamSubscription<UserModel?> _session;

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _session = _repo.authStateChanges
        .map((account) => account?.uid)
        .distinct()
        .switchMap(
          (uid) => uid == null
              ? Stream<UserModel?>.value(null)
              : _repo.userStream(uid).startWith(null),
        )
        .listen(
          _setProfile,
          onError: (Object _) {
            _setProfile(null);
            errorMessage.value =
                'Could not verify your account. Sign in again.';
          },
        );
  }

  void _setProfile(UserModel? profile) {
    final previousId = user.value?.id;
    user.value = profile;
    if (previousId != null &&
        previousId != profile?.id &&
        Get.currentRoute.isNotEmpty &&
        Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void onClose() {
    _session.cancel();
    super.onClose();
  }

  bool get isAuthenticated => user.value != null;
  UserModel? get currentUser => user.value;

  Future<void> signIn({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final userModel = await _repo.signIn(email: email, password: password);
      if (_repo.currentFirebaseUser?.uid != userModel.id) return;
      user.value = userModel;
      Get.offAllNamed(AppRoutes.main);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapFirebaseError(e.code);
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final userModel = await _repo.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      if (_repo.currentFirebaseUser?.uid != userModel.id) return;
      user.value = userModel;
      Get.offAllNamed(AppRoutes.main);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapFirebaseError(e.code);
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _repo.sendPasswordResetEmail(email);
      Get.snackbar(
        'Email Sent',
        'Password reset link sent to $email',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapFirebaseError(e.code);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _setProfile(null);
  }

  String _mapFirebaseError(String code) {
    return switch (code) {
      'user-not-found' => 'No account found with this email.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-email' => 'Please enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'email-already-in-use' => 'An account already exists with this email.',
      'weak-password' => 'Password must be at least 6 characters.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' => 'Check your internet connection.',
      _ => 'Authentication failed. Please try again.',
    };
  }
}
