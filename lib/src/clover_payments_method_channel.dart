import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'clover_payments_platform_interface.dart';
import 'exceptions/clover_exception.dart';

class MethodChannelCloverPayments extends CloverPaymentsPlatform {
  @visibleForTesting
  static const methodChannel = MethodChannel('clover_payments');

  @visibleForTesting
  static const eventChannel = EventChannel('clover_payments/events');

  Stream<DeviceEvent>? _deviceEventStream;
  Stream<PrintEvent>? _printEventStream;
  Stream<dynamic>? _rawEventStream;

  Stream<dynamic> get _events {
    _rawEventStream ??= eventChannel.receiveBroadcastStream();
    return _rawEventStream!;
  }

  @override
  Future<void> initialize({required String remoteApplicationId}) async {
    try {
      await methodChannel.invokeMethod<void>('initialize', {
        'remoteApplicationId': remoteApplicationId,
      });
    } on PlatformException catch (e) {
      throw CloverException(code: e.code, message: e.message ?? '');
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await methodChannel.invokeMethod<void>('dispose');
    } on PlatformException catch (e) {
      throw CloverException(code: e.code, message: e.message ?? '');
    }
  }

  @override
  Future<BootstrapInfo> getBootstrapInfo() async {
    try {
      final result = await methodChannel.invokeMapMethod<String, dynamic>(
        'getBootstrapInfo',
      );
      return BootstrapInfo.fromMap(result!);
    } on PlatformException catch (e) {
      throw CloverException(code: e.code, message: e.message ?? '');
    }
  }

  @override
  Future<PaymentResult> sale(PaymentRequest request) async {
    try {
      final result = await methodChannel.invokeMapMethod<String, dynamic>(
        'sale',
        request.toMap(),
      );
      return PaymentResult.fromMap(result!);
    } on PlatformException catch (e) {
      throw CloverException(code: e.code, message: e.message ?? '');
    }
  }

  @override
  Stream<DeviceEvent> get deviceEvents {
    _deviceEventStream ??= _events
        .where((e) => e is Map && e['channel'] == 'device')
        .map((e) => DeviceEvent.fromMap(Map<String, dynamic>.from(e as Map)));
    return _deviceEventStream!;
  }

  @override
  Future<void> printImage(Uint8List bytes) async {
    try {
      await methodChannel.invokeMethod<void>('printImage', {'bytes': bytes});
    } on PlatformException catch (e) {
      throw CloverException(code: e.code, message: e.message ?? '');
    }
  }

  @override
  Stream<PrintEvent> get printEvents {
    _printEventStream ??= _events
        .where((e) => e is Map && e['channel'] == 'print')
        .map((e) => PrintEvent.fromMap(Map<String, dynamic>.from(e as Map)));
    return _printEventStream!;
  }
}
