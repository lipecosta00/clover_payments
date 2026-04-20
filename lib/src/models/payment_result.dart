import 'card_transaction.dart';

class PaymentResult {
  const PaymentResult({
    required this.success,
    this.reason,
    this.message,
    this.paymentId,
    this.externalPaymentId,
    this.amountCents,
    this.tipAmountCents,
    this.cardTransaction,
  });

  final bool success;
  final String? reason;
  final String? message;
  final String? paymentId;
  final String? externalPaymentId;
  final int? amountCents;
  final int? tipAmountCents;
  final CardTransaction? cardTransaction;

  factory PaymentResult.fromMap(Map<String, dynamic> map) {
    final cardMap = map['cardTransaction'] as Map?;
    return PaymentResult(
      success: map['success'] as bool,
      reason: map['reason'] as String?,
      message: map['message'] as String?,
      paymentId: map['paymentId'] as String?,
      externalPaymentId: map['externalPaymentId'] as String?,
      amountCents: map['amountCents'] as int?,
      tipAmountCents: map['tipAmountCents'] as int?,
      cardTransaction: cardMap != null
          ? CardTransaction.fromMap(Map<String, dynamic>.from(cardMap))
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'success': success,
        'reason': reason,
        'message': message,
        'paymentId': paymentId,
        'externalPaymentId': externalPaymentId,
        'amountCents': amountCents,
        'tipAmountCents': tipAmountCents,
        'cardTransaction': cardTransaction?.toMap(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentResult &&
          success == other.success &&
          reason == other.reason &&
          paymentId == other.paymentId &&
          amountCents == other.amountCents;

  @override
  int get hashCode => Object.hash(success, reason, paymentId, amountCents);

  @override
  String toString() =>
      'PaymentResult(success: $success, reason: $reason, amountCents: $amountCents)';
}
