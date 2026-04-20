import 'payment_result.dart';

enum PrintEventType { paymentReceiptPrint, merchantReceiptPrint, receiptPrint }

class PrintEvent {
  const PrintEvent({
    required this.type,
    this.receiptText,
    this.payment,
  });

  final PrintEventType type;
  final String? receiptText;
  final PaymentResult? payment;

  factory PrintEvent.fromMap(Map<String, dynamic> map) {
    final paymentMap = map['payment'] as Map?;
    return PrintEvent(
      type: PrintEventType.values.byName(map['type'] as String),
      receiptText: map['receiptText'] as String?,
      payment: paymentMap != null
          ? PaymentResult.fromMap(Map<String, dynamic>.from(paymentMap))
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type.name,
        'receiptText': receiptText,
        'payment': payment?.toMap(),
      };

  @override
  String toString() => 'PrintEvent(type: $type)';
}
