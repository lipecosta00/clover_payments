import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'clover_payments_method_channel.dart';

abstract class CloverPaymentsPlatform extends PlatformInterface {
  /// Constructs a CloverPaymentsPlatform.
  CloverPaymentsPlatform() : super(token: _token);

  static final Object _token = Object();

  static CloverPaymentsPlatform _instance = MethodChannelCloverPayments();

  /// The default instance of [CloverPaymentsPlatform] to use.
  ///
  /// Defaults to [MethodChannelCloverPayments].
  static CloverPaymentsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [CloverPaymentsPlatform] when
  /// they register themselves.
  static set instance(CloverPaymentsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
