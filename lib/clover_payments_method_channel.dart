import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'clover_payments_platform_interface.dart';

/// An implementation of [CloverPaymentsPlatform] that uses method channels.
class MethodChannelCloverPayments extends CloverPaymentsPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('clover_payments');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
