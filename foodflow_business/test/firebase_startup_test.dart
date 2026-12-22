import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodflow_business/firebase_options.dart';

void main() {
  testWidgets('blocked startup never opens workspace and restart recovers', (
    tester,
  ) async {
    var opened = 0;
    Widget workspace() {
      opened++;
      return const SizedBox();
    }

    await tester.pumpWidget(await startup(workspace));
    expect(opened, 0);
    expect(find.textContaining('Firebase'), findsOneWidget);
    await tester.pumpWidget(
      await startup(
        workspace,
        initialize: () async {
          throw StateError('private details');
        },
      ),
    );
    expect(opened, 0);
    expect(find.textContaining('private details'), findsNothing);
    await tester.pumpWidget(await startup(workspace, initialize: () async {}));
    expect(opened, 1);
  });
}
