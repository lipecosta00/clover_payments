import 'package:flutter_test/flutter_test.dart';

import 'package:clover_payments/src/models/bootstrap_info.dart';
import 'package:clover_payments/src/models/device_info.dart';
import 'package:clover_payments/src/models/merchant_info.dart';

void main() {
  group('BootstrapInfo', () {
    test('isComplete is false when merchant is null', () {
      const info = BootstrapInfo(
        success: true,
        device: DeviceInfo(serial: 'C123'),
      );
      expect(info.isComplete, isFalse);
    });

    test('isComplete is false when device is null', () {
      const info = BootstrapInfo(
        success: true,
        merchant: MerchantInfo(taxId: '12345678000199'),
      );
      expect(info.isComplete, isFalse);
    });

    test('isComplete is true when both are present', () {
      const info = BootstrapInfo(
        success: true,
        merchant: MerchantInfo(taxId: '12345678000199'),
        device: DeviceInfo(serial: 'C123'),
      );
      expect(info.isComplete, isTrue);
    });

    test('cnpj shortcut delegates to merchant.taxId', () {
      const info = BootstrapInfo(
        success: true,
        merchant: MerchantInfo(taxId: '00000000000191'),
      );
      expect(info.cnpj, '00000000000191');
    });

    test('cnpj is null when merchant is null', () {
      const info = BootstrapInfo(success: false);
      expect(info.cnpj, isNull);
    });

    test('fromMap preserves merchantError', () {
      final info = BootstrapInfo.fromMap({
        'success': false,
        'merchant': null,
        'device': null,
        'merchantError': 'Account not activated',
        'deviceError': null,
      });
      expect(info.merchantError, 'Account not activated');
      expect(info.isComplete, isFalse);
    });

    test('fromMap round-trips correctly', () {
      const original = BootstrapInfo(
        success: true,
        merchant: MerchantInfo(id: 'M1', name: 'Store', taxId: '12345678000199'),
        device: DeviceInfo(serial: 'ABC', isFallbackSerial: false),
      );
      final restored = BootstrapInfo.fromMap(original.toMap());
      expect(restored.cnpj, '12345678000199');
      expect(restored.device?.serial, 'ABC');
    });
  });
}
