import 'dart:typed_data';

import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'clover_payments_method_channel.dart';
import 'models/bootstrap_info.dart';
import 'models/device_event.dart';
import 'models/payment_request.dart';
import 'models/payment_result.dart';
import 'models/print_event.dart';

export 'models/bootstrap_info.dart';
export 'models/card_transaction.dart';
export 'models/device_event.dart';
export 'models/device_info.dart';
export 'models/merchant_info.dart';
export 'models/payment_request.dart';
export 'models/payment_result.dart';
export 'models/payment_type.dart';
export 'models/print_event.dart';

abstract class CloverPaymentsPlatform extends PlatformInterface {
  CloverPaymentsPlatform() : super(token: _token);

  static final Object _token = Object();

  static CloverPaymentsPlatform _instance = MethodChannelCloverPayments();

  static CloverPaymentsPlatform get instance => _instance;

  static set instance(CloverPaymentsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Initializes the Clover Payment Connector.
  /// [remoteApplicationId] is the RAID from your Clover Developer Dashboard.
  Future<void> initialize({required String remoteApplicationId});

  /// Disconnects and cleans up the Payment Connector.
  Future<void> dispose();

  /// Retrieves merchant CNPJ, name, and device serial.
  /// Safe to call before [initialize] — does not require a Payment Connector.
  Future<BootstrapInfo> getBootstrapInfo();

  /// Processes a payment. The flow depends on [request.type]:
  /// - [PaymentType.credit] / [PaymentType.debit] → Payment Connector
  /// - [PaymentType.pix] → SiTef Sales App Intent (transaction code 122)
  Future<PaymentResult> sale(PaymentRequest request);

  /// Stream of device lifecycle events (connected, ready, disconnected, error).
  Stream<DeviceEvent> get deviceEvents;

  /// Stream of print receipt callbacks from the Payment Connector.
  Stream<PrintEvent> get printEvents;

  /// Sends raw PNG/JPEG bytes to the Clover terminal printer.
  /// Render a Flutter widget to bytes first via [RepaintBoundary.toImage].
  Future<void> printImage(Uint8List bytes);
}

