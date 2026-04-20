class DeviceInfo {
  const DeviceInfo({
    this.serial,
    this.uuid,
    this.model,
    this.productCategory,
    this.isFallbackSerial = false,
  });

  final String? serial;
  final String? uuid;
  final String? model;
  final String? productCategory;

  /// True when [serial] was read from `Build.getSerial()` instead of the Clover SDK.
  final bool isFallbackSerial;

  factory DeviceInfo.fromMap(Map<String, dynamic> map) {
    return DeviceInfo(
      serial: map['serial'] as String?,
      uuid: map['uuid'] as String?,
      model: map['model'] as String?,
      productCategory: map['productCategory'] as String?,
      isFallbackSerial: map['isFallbackSerial'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'serial': serial,
        'uuid': uuid,
        'model': model,
        'productCategory': productCategory,
        'isFallbackSerial': isFallbackSerial,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceInfo && serial == other.serial && uuid == other.uuid;

  @override
  int get hashCode => Object.hash(serial, uuid);

  @override
  String toString() =>
      'DeviceInfo(serial: $serial, model: $model, isFallbackSerial: $isFallbackSerial)';
}
