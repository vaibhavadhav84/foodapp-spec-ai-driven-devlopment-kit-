import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models/merchant_session.dart';
import '../controllers/auth_controller.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../../../dashboard/presentation/screens/main_screen.dart';

/// All named routes resolve through the same session decision.
class MerchantGate extends StatelessWidget {
  const MerchantGate({super.key, this.approvedPage, this.register = false});

  final Widget Function()? approvedPage;
  final bool register;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      final session = auth.session.value;
      switch (session.access) {
        case MerchantAccess.loading:
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FoodFlowLogo(size: 96),
                  SizedBox(height: 24),
                  CircularProgressIndicator(semanticsLabel: 'Loading FoodFlow Business'),
                ],
              ),
            ),
          );
        case MerchantAccess.signedOut:
          return register ? const RegisterScreen() : const LoginScreen();
        case MerchantAccess.incomplete:
          return RegisterScreen(key: ValueKey(auth.signedInEmail), accountEmail: auth.signedInEmail);
        case MerchantAccess.active:
          return approvedPage?.call() ?? const MainScreen();
        default:
          final (title, message) = switch (session.access) {
            MerchantAccess.pending => ('Application pending', 'Your store is under review. Your decision will appear here.'),
            MerchantAccess.rejected => ('Application declined', session.reason ?? 'The reviewer did not record a reason.'),
            MerchantAccess.suspended => ('Store suspended', 'Store management is unavailable while your store is suspended.'),
            MerchantAccess.unauthorized => ('Merchant account required', 'Sign in with the account linked to your store.'),
            _ => ('Unable to confirm store status', 'Check your connection and try again.'),
          };
          return Scaffold(
            appBar: AppBar(
              leading: const Center(child: FoodFlowLogo(size: 36)),
              titleSpacing: 4,
              title: const Text('Merchant application'),
            ),
            body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12), Text(message),
              if (session.access == MerchantAccess.unavailable)
                TextButton(onPressed: auth.retry, child: const Text('Try again')),
              TextButton(onPressed: auth.signOut, child: const Text('Sign out')),
            ])),
          );
      }
    });
  }
}
