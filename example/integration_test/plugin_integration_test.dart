import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:clover_payments/clover_payments.dart';

// Integration tests run on a real Clover terminal.
// Set kRaid to your RAID before running on device.
const String kRaid = 'YOUR_RAID_HERE';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('getBootstrapInfo returns CNPJ and serial', (tester) async {
    final info = await CloverPayments.instance.getBootstrapInfo();

    expect(info.success, isTrue);
    expect(info.cnpj, isNotNull);
    // CNPJ must be 14 digits
    expect(info.cnpj, matches(RegExp(r'^\d{14}$')));
    expect(info.device?.serial, isNotNull);
    expect(info.isComplete, isTrue);
  });

  testWidgets('initialize connects Payment Connector', (tester) async {
    await expectLater(
      CloverPayments.instance.initialize(remoteApplicationId: kRaid),
      completes,
    );

    // After initialize, deviceEvents stream must be accessible
    expect(CloverPayments.instance.deviceEvents, isNotNull);

    await CloverPayments.instance.dispose();
  });

  testWidgets('sale throws NOT_INITIALIZED before initialize()', (tester) async {
    expect(
      () => CloverPayments.instance.sale(
        PaymentRequest(
          type: PaymentType.credit,
          amountCents: 100,
          externalId: 'test-ext',
        ),
      ),
      throwsA(
        isA<CloverException>()
            .having((e) => e.code, 'code', CloverException.notInitialized),
      ),
    );
  });
}
