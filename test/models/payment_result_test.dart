import 'package:flutter_test/flutter_test.dart';

import 'package:clover_payments/src/models/payment_result.dart';

void main() {
  group('PaymentResult', () {
    test('fromMap with full cardTransaction', () {
      final result = PaymentResult.fromMap({
        'success': true,
        'reason': 'APPROVED',
        'message': null,
        'paymentId': 'P1',
        'externalPaymentId': 'E1',
        'amountCents': 5000,
        'tipAmountCents': 500,
        'cardTransaction': {
          'cardType': 'VISA',
          'last4': '9999',
          'entryType': 'EMV',
          'authCode': 'XYZ',
        },
      });

      expect(result.success, isTrue);
      expect(result.amountCents, 5000);
      expect(result.cardTransaction?.last4, '9999');
      expect(result.cardTransaction?.authCode, 'XYZ');
    });

    test('fromMap with null cardTransaction', () {
      final result = PaymentResult.fromMap({
        'success': false,
        'reason': 'DECLINED',
        'cardTransaction': null,
      });

      expect(result.success, isFalse);
      expect(result.cardTransaction, isNull);
    });

    test('toMap preserves all fields', () {
      const result = PaymentResult(
        success: true,
        reason: 'APPROVED',
        amountCents: 1000,
      );
      final map = result.toMap();
      expect(map['success'], isTrue);
      expect(map['reason'], 'APPROVED');
      expect(map['amountCents'], 1000);
    });
  });
}
