import 'package:flutter_test/flutter_test.dart';

import 'package:clover_payments/src/exceptions/clover_exception.dart';
import 'package:clover_payments/src/models/payment_request.dart';
import 'package:clover_payments/src/models/payment_type.dart';

void main() {
  group('PaymentRequest', () {
    test('creates valid request', () {
      final req = PaymentRequest(
        type: PaymentType.credit,
        amountCents: 1000,
        externalId: 'ext-1',
      );
      expect(req.amountCents, 1000);
      expect(req.type, PaymentType.credit);
    });

    test('throws INVALID_AMOUNT for zero amount', () {
      expect(
        () => PaymentRequest(
          type: PaymentType.debit,
          amountCents: 0,
          externalId: 'ext-1',
        ),
        throwsA(
          isA<CloverException>()
              .having((e) => e.code, 'code', CloverException.invalidAmount),
        ),
      );
    });

    test('throws INVALID_AMOUNT for negative amount', () {
      expect(
        () => PaymentRequest(
          type: PaymentType.pix,
          amountCents: -100,
          externalId: 'ext-1',
        ),
        throwsA(isA<CloverException>()),
      );
    });

    test('toMap includes all required keys', () {
      final map = PaymentRequest(
        type: PaymentType.pix,
        amountCents: 2500,
        externalId: 'ext-pix',
        description: 'Test PIX',
      ).toMap();

      expect(map['type'], 'pix');
      expect(map['amountCents'], 2500);
      expect(map['externalId'], 'ext-pix');
      expect(map['description'], 'Test PIX');
    });

    test('fromMap round-trips all PaymentType values', () {
      for (final type in PaymentType.values) {
        final req = PaymentRequest(
          type: type,
          amountCents: 100,
          externalId: 'id',
        );
        final restored = PaymentRequest.fromMap(req.toMap());
        expect(restored.type, type);
        expect(restored.amountCents, 100);
      }
    });
  });
}
