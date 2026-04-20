class CloverException implements Exception {
  const CloverException({
    required this.code,
    required this.message,
    this.details,
  });

  final String code;
  final String message;
  final dynamic details;

  // Standard error codes
  static const String notInitialized = 'NOT_INITIALIZED';
  static const String invalidAmount = 'INVALID_AMOUNT';
  static const String bootstrapFailed = 'BOOTSTRAP_FAILED';
  static const String deviceNotConnected = 'DEVICE_NOT_CONNECTED';
  static const String pixIntentNotFound = 'PIX_INTENT_NOT_FOUND';
  static const String paymentFailed = 'PAYMENT_FAILED';
  static const String platformException = 'PLATFORM_EXCEPTION';

  @override
  String toString() => 'CloverException($code): $message';
}
