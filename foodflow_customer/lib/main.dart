import 'package:material_ui/material_ui.dart';
import 'app/food_flow_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(await startup(() => const FoodFlowApp()));
}
