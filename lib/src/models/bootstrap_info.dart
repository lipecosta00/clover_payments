import 'device_info.dart';
import 'merchant_info.dart';

class BootstrapInfo {
  const BootstrapInfo({
    required this.success,
    this.merchant,
    this.device,
    this.merchantError,
    this.deviceError,
  });

  final bool success;
  final MerchantInfo? merchant;
  final DeviceInfo? device;
  final String? merchantError;
  final String? deviceError;

  /// True when both merchant and device data were loaded successfully.
  bool get isComplete => merchant != null && device != null;

  /// Convenience shortcut for CNPJ.
  String? get cnpj => merchant?.taxId;

  factory BootstrapInfo.fromMap(Map<String, dynamic> map) {
    final merchantMap = map['merchant'] as Map?;
    final deviceMap = map['device'] as Map?;
    return BootstrapInfo(
      success: map['success'] as bool,
      merchant: merchantMap != null
          ? MerchantInfo.fromMap(Map<String, dynamic>.from(merchantMap))
          : null,
      device: deviceMap != null
          ? DeviceInfo.fromMap(Map<String, dynamic>.from(deviceMap))
          : null,
      merchantError: map['merchantError'] as String?,
      deviceError: map['deviceError'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'success': success,
        'merchant': merchant?.toMap(),
        'device': device?.toMap(),
        'merchantError': merchantError,
        'deviceError': deviceError,
      };

  @override
  String toString() =>
      'BootstrapInfo(success: $success, cnpj: $cnpj, isComplete: $isComplete)';
}
