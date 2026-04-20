import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clover_payments/src/clover_payments_method_channel.dart';
import 'package:clover_payments/src/models/payment_request.dart';
import 'package:clover_payments/src/models/payment_type.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelCloverPayments platform;
  const channel = MethodChannel('clover_payments');

  setUp(() {
    platform = MethodChannelCloverPayments();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      switch (call.method) {
        case 'getBootstrapInfo':
          return {
            'success': true,
            'merchant': {
              'id': 'M1',
              'name': 'Test Store',
              'taxId': '12345678000199',
              'currency': 'BRL',
            },
            'device': {
              'serial': 'C123ABC',
              'uuid': 'uuid-001',
              'model': 'Clover Flex',
              'isFallbackSerial': false,
            },
          };
        case 'sale':
          final args = call.arguments as Map;
          return {
            'success': true,
            'reason': 'APPROVED',
            'amountCents': args['amountCents'],
            'cardTransaction': {
              'cardType': 'VISA',
              'last4': '1234',
              'entryType': 'EMV',
              'authCode': 'ABC123',
            },
          };
        case 'initialize':
        case 'dispose':
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getBootstrapInfo returns BootstrapInfo with CNPJ', () async {
    final info = await platform.getBootstrapInfo();
    expect(info.success, isTrue);
    expect(info.cnpj, '12345678000199');
    expect(info.merchant?.name, 'Test Store');
    expect(info.device?.serial, 'C123ABC');
    expect(info.isComplete, isTrue);
  });

  test('sale maps PaymentRequest and returns PaymentResult', () async {
    final result = await platform.sale(
      PaymentRequest(
        type: PaymentType.credit,
        amountCents: 5000,
        externalId: 'ext-1',
      ),
    );
    expect(result.success, isTrue);
    expect(result.amountCents, 5000);
    expect(result.cardTransaction?.cardType, 'VISA');
    expect(result.cardTransaction?.last4, '1234');
  });

  test('initialize sends remoteApplicationId to channel', () async {
    await expectLater(
      platform.initialize(remoteApplicationId: 'RAID-123'),
      completes,
    );
  });
}
