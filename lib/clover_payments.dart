import 'dart:typed_data';

import 'src/clover_payments_platform_interface.dart';
import 'src/exceptions/clover_exception.dart';

export 'src/clover_payments_platform_interface.dart';
export 'src/exceptions/clover_exception.dart';

/// Main entry point for the Clover Payments plugin.
///
/// Usage:
/// ```dart
/// // 1. Bootstrap before login (no RAID needed)
/// final info = await CloverPayments.instance.getBootstrapInfo();
/// print(info.cnpj); // merchant CNPJ
///
/// // 2. Initialize after login
/// await CloverPayments.instance.initialize(remoteApplicationId: 'YOUR_RAID');
///
/// // 3. Process a payment
/// final result = await CloverPayments.instance.sale(
///   PaymentRequest(type: PaymentType.credit, amountCents: 1000, externalId: 'uuid'),
/// );
/// ```
class CloverPayments {
  CloverPayments._();

  static final CloverPayments instance = CloverPayments._();

  bool _initialized = false;

  /// Initializes the Clover Payment Connector.
  ///
  /// Must be called once after login before calling [sale] or subscribing to
  /// [deviceEvents] or [printEvents].
  ///
  /// [remoteApplicationId] is the RAID from your Clover Developer Dashboard.
  Future<void> initialize({required String remoteApplicationId}) async {
    await CloverPaymentsPlatform.instance
        .initialize(remoteApplicationId: remoteApplicationId);
    _initialized = true;
  }

  /// Retrieves merchant CNPJ, name, and terminal serial number.
  ///
  /// Safe to call **before** [initialize] — useful on the splash screen to
  /// pre-fill login forms with the merchant's CNPJ for transparent auth.
  Future<BootstrapInfo> getBootstrapInfo() {
    return CloverPaymentsPlatform.instance.getBootstrapInfo();
  }

  /// Processes a payment.
  ///
  /// [request.type] determines the flow:
  /// - [PaymentType.credit] / [PaymentType.debit] → Payment Connector
  /// - [PaymentType.pix] → SiTef Sales App Intent
  ///
  /// Throws [CloverException] with code [CloverException.notInitialized] if
  /// [initialize] has not been called.
  Future<PaymentResult> sale(PaymentRequest request) {
    _assertInitialized();
    return CloverPaymentsPlatform.instance.sale(request);
  }

  /// Stream of device lifecycle events (connected, ready, disconnected, error).
  ///
  /// Subscribe after calling [initialize].
  Stream<DeviceEvent> get deviceEvents {
    _assertInitialized();
    return CloverPaymentsPlatform.instance.deviceEvents;
  }

  /// Stream of print receipt callbacks from the Payment Connector.
  ///
  /// Subscribe after calling [initialize].
  Stream<PrintEvent> get printEvents {
    _assertInitialized();
    return CloverPaymentsPlatform.instance.printEvents;
  }

  /// Sends a widget snapshot to the Clover terminal printer.
  ///
  /// Capture the widget bytes first:
  /// ```dart
  /// final boundary = repaintKey.currentContext!.findRenderObject()
  ///     as RenderRepaintBoundary;
  /// final image = await boundary.toImage(pixelRatio: 2.0);
  /// final byteData = await image.toByteData(format: ImageByteFormat.png);
  /// final bytes = byteData!.buffer.asUint8List();
  /// await CloverPayments.instance.printImage(bytes);
  /// ```
  Future<void> printImage(Uint8List bytes) {
    _assertInitialized();
    return CloverPaymentsPlatform.instance.printImage(bytes);
  }

  /// Disconnects the Payment Connector and releases resources.
  Future<void> dispose() async {
    if (_initialized) {
      _initialized = false;
      await CloverPaymentsPlatform.instance.dispose();
    }
  }

  void _assertInitialized() {
    if (!_initialized) {
      throw const CloverException(
        code: CloverException.notInitialized,
        message: 'Call CloverPayments.instance.initialize() before use.',
      );
    }
  }
}
