import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:clover_payments/clover_payments.dart';

class _FakePlatform with MockPlatformInterfaceMixin implements CloverPaymentsPlatform {
  bool initializeCalled = false;
  bool disposeCalled = false;

  BootstrapInfo bootstrapResponse = const BootstrapInfo(
    success: true,
    merchant: MerchantInfo(taxId: '12345678000199', name: 'Test Store'),
  );

  PaymentResult saleResponse = const PaymentResult(
    success: true,
    reason: 'APPROVED',
    amountCents: 5000,
  );

  final StreamController<DeviceEvent> _deviceController =
      StreamController<DeviceEvent>.broadcast();
  final StreamController<PrintEvent> _printController =
      StreamController<PrintEvent>.broadcast();

  @override
  Future<void> initialize({required String remoteApplicationId}) async {
    initializeCalled = true;
  }

  @override
  Future<void> dispose() async {
    disposeCalled = true;
    await _deviceController.close();
    await _printController.close();
  }

  @override
  Future<BootstrapInfo> getBootstrapInfo() async => bootstrapResponse;

  @override
  Future<PaymentResult> sale(PaymentRequest request) async => saleResponse;

  @override
  Stream<DeviceEvent> get deviceEvents => _deviceController.stream;

  @override
  Stream<PrintEvent> get printEvents => _printController.stream;

  @override
  Future<void> printImage(Uint8List bytes) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePlatform fakePlatform;

  setUp(() async {
    fakePlatform = _FakePlatform();
    CloverPaymentsPlatform.instance = fakePlatform;
    await CloverPayments.instance.dispose();
  });

  group('before initialize()', () {
    test('sale() throws NOT_INITIALIZED', () {
      expect(
        () => CloverPayments.instance.sale(
          PaymentRequest(
            type: PaymentType.credit,
            amountCents: 1000,
            externalId: 'ext-1',
          ),
        ),
        throwsA(
          isA<CloverException>()
              .having((e) => e.code, 'code', CloverException.notInitialized),
        ),
      );
    });

    test('deviceEvents throws NOT_INITIALIZED', () {
      expect(
        () => CloverPayments.instance.deviceEvents,
        throwsA(isA<CloverException>()),
      );
    });

    test('printEvents throws NOT_INITIALIZED', () {
      expect(
        () => CloverPayments.instance.printEvents,
        throwsA(isA<CloverException>()),
      );
    });

    test('getBootstrapInfo() works without initialize()', () async {
      final info = await CloverPayments.instance.getBootstrapInfo();
      expect(info.cnpj, '12345678000199');
      expect(info.merchant?.name, 'Test Store');
    });
  });

  group('after initialize()', () {
    setUp(() async {
      await CloverPayments.instance.initialize(remoteApplicationId: 'RAID-TEST');
    });

    test('sale() delegates to platform', () async {
      final result = await CloverPayments.instance.sale(
        PaymentRequest(
          type: PaymentType.credit,
          amountCents: 5000,
          externalId: 'ext-1',
        ),
      );
      expect(result.success, isTrue);
      expect(result.amountCents, 5000);
    });

    test('sale() passes PIX type through', () async {
      fakePlatform.saleResponse = const PaymentResult(
        success: true,
        reason: 'APPROVED',
        amountCents: 2000,
      );
      final result = await CloverPayments.instance.sale(
        PaymentRequest(
          type: PaymentType.pix,
          amountCents: 2000,
          externalId: 'pix-1',
        ),
      );
      expect(result.success, isTrue);
    });

    test('deviceEvents stream is accessible', () {
      expect(CloverPayments.instance.deviceEvents, isNotNull);
    });

    test('printEvents stream is accessible', () {
      expect(CloverPayments.instance.printEvents, isNotNull);
    });

    test('dispose() prevents subsequent sale()', () async {
      await CloverPayments.instance.dispose();
      expect(fakePlatform.disposeCalled, isTrue);
      expect(
        () => CloverPayments.instance.sale(
          PaymentRequest(
            type: PaymentType.debit,
            amountCents: 500,
            externalId: 'ext-2',
          ),
        ),
        throwsA(isA<CloverException>()),
      );
    });
  });
}
