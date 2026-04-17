import 'package:flutter_test/flutter_test.dart';
import 'package:clover_payments/clover_payments.dart';
import 'package:clover_payments/clover_payments_platform_interface.dart';
import 'package:clover_payments/clover_payments_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockCloverPaymentsPlatform
    with MockPlatformInterfaceMixin
    implements CloverPaymentsPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final CloverPaymentsPlatform initialPlatform = CloverPaymentsPlatform.instance;

  test('$MethodChannelCloverPayments is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelCloverPayments>());
  });

  test('getPlatformVersion', () async {
    CloverPayments cloverPaymentsPlugin = CloverPayments();
    MockCloverPaymentsPlatform fakePlatform = MockCloverPaymentsPlatform();
    CloverPaymentsPlatform.instance = fakePlatform;

    expect(await cloverPaymentsPlugin.getPlatformVersion(), '42');
  });
}
