import 'dart:async';
import 'package:get/get.dart';
import 'package:rxdart/rxdart.dart' show StartWithExtension, SwitchMapExtension, OnErrorExtensions;
import '../../../../core/constants/app_enums.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/auth_repository.dart';
import '../../domain/models/merchant_session.dart';

class AuthController extends GetxController {
  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  final session = const MerchantSession(MerchantAccess.loading).obs;
  final RxBool isLoading = false.obs;
  StreamSubscription<MerchantSession>? _subscription;

  String? get signedInEmail => _repository.signedInEmail;
  String? get currentBusinessId => session.value.activeBusinessId;

  @override
  void onInit() {
    super.onInit();
    _listen();
  }

  void _listen() {
    _subscription = _repository.watchSession().listen(_update,
        onError: (Object _) => _update(const MerchantSession(MerchantAccess.unavailable)));
  }

  void _update(MerchantSession next) {
    final previous = session.value;
    session.value = next;
    // Discard detail pages and dialogs opened inside the previous store.
    if ((previous.activeBusinessId != null &&
            previous.activeBusinessId != next.activeBusinessId) ||
        (next.activeBusinessId != null && previous.activeBusinessId == null)) {
      if (Get.currentRoute.isNotEmpty && Get.currentRoute != AppRoutes.splash) {
        Get.offAllNamed(AppRoutes.splash);
      }
    }
  }

  Future<void> retry() async {
    await _subscription?.cancel();
    _update(const MerchantSession(MerchantAccess.loading));
    _listen();
  }

  Stream<T> watchApprovedStore<T>(Stream<T> Function(String) watch, T empty) {
    return session.stream.startWith(session.value)
        .map((s) => s.activeBusinessId).distinct().switchMap((id) {
      if (id == null) return Stream.value(empty);
      return watch(id).startWith(empty).onErrorReturnWith((error, stack) {
        // Clear records on a denied read and let the owner retry access.
        if (currentBusinessId == id) {
          _update(const MerchantSession(MerchantAccess.unavailable));
        }
        return empty;
      });
    });
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }

  Future<void> _run(String failure, Future<void> Function() action) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await action();
    } catch (error) {
      Get.snackbar(failure, error.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn(String email, String password) => _run('Sign-in failed',
      () => _repository.signIn(email: email, password: password));

  Future<void> registerBusinessOwner({
    required String name, required String email, required String phone,
    required String password, required String businessName, required BusinessType businessType,
  }) => _run('Application could not be confirmed', () =>
      _repository.registerBusinessOwner(name: name, email: email, phone: phone,
          password: password, businessName: businessName, businessType: businessType));

  Future<void> sendPasswordReset(String email) => _run('Password reset failed', () async {
    await _repository.sendPasswordReset(email);
    Get.snackbar('Password reset requested', 'Check your inbox for reset instructions.',
        snackPosition: SnackPosition.BOTTOM);
  });

  Future<void> signOut() => _run('Sign-out failed', _repository.signOut);
}
