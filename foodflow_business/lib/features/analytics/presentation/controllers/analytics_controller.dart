import 'package:get/get.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/analytics_repository.dart';
import '../../domain/models/analytics_model.dart';

class AnalyticsController extends GetxController {
  final AnalyticsRepository _analyticsRepository = AnalyticsRepository();
  final AuthController _authController = Get.find<AuthController>();

  final Rx<BusinessAnalyticsSummary> summary =
      Rx<BusinessAnalyticsSummary>(BusinessAnalyticsSummary.empty());

  @override
  void onInit() {
    super.onInit();
    ever(_authController.currentUser, (user) {
      if (user?.businessId != null) {
        summary.bindStream(
          _analyticsRepository.watchAnalytics(user!.businessId!),
        );
      }
    });

    if (_authController.currentBusinessId != null) {
      summary.bindStream(
        _analyticsRepository.watchAnalytics(_authController.currentBusinessId!),
      );
    }
  }
}
