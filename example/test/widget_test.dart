import 'package:flutter_test/flutter_test.dart';

import 'package:clover_payments_example/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const CloverPaymentsExampleApp());
    expect(find.byType(CloverPaymentsExampleApp), findsOneWidget);
  });
}
