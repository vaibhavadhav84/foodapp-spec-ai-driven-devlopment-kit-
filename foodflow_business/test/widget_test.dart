import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_business/app/food_flow_business_app.dart';

void main() {
  testWidgets('Business app loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FoodFlowBusinessApp());
    expect(find.byType(FoodFlowBusinessApp), findsOneWidget);
  });
}
