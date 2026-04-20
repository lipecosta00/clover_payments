import '../exceptions/clover_exception.dart';
import 'payment_type.dart';

class PaymentRequest {
  PaymentRequest({
    required this.type,
    required this.amountCents,
    required this.externalId,
    this.description,
  }) {
    if (amountCents <= 0) {
      throw const CloverException(
        code: CloverException.invalidAmount,
        message: 'amountCents must be greater than 0.',
      );
    }
  }

  final PaymentType type;

  /// Amount in centavos (e.g. R$10.00 = 1000).
  final int amountCents;

  /// Idempotency key — use a UUID to prevent duplicate charges.
  final String externalId;

  final String? description;

  factory PaymentRequest.fromMap(Map<String, dynamic> map) {
    return PaymentRequest(
      type: PaymentType.values.byName(map['type'] as String),
      amountCents: map['amountCents'] as int,
      externalId: map['externalId'] as String,
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type.name,
        'amountCents': amountCents,
        'externalId': externalId,
        if (description != null) 'description': description,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentRequest &&
          type == other.type &&
          amountCents == other.amountCents &&
          externalId == other.externalId &&
          description == other.description;

  @override
  int get hashCode => Object.hash(type, amountCents, externalId, description);

  @override
  String toString() =>
      'PaymentRequest(type: $type, amountCents: $amountCents, externalId: $externalId)';
}
