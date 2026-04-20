class MerchantInfo {
  const MerchantInfo({
    this.id,
    this.name,
    this.taxId,
    this.currency,
    this.phone,
    this.address,
  });

  final String? id;
  final String? name;

  /// CNPJ — e.g. "12345678000199" (14 digits, no formatting).
  final String? taxId;

  final String? currency;
  final String? phone;
  final String? address;

  factory MerchantInfo.fromMap(Map<String, dynamic> map) {
    return MerchantInfo(
      id: map['id'] as String?,
      name: map['name'] as String?,
      taxId: map['taxId'] as String?,
      currency: map['currency'] as String?,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'taxId': taxId,
        'currency': currency,
        'phone': phone,
        'address': address,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MerchantInfo && id == other.id && taxId == other.taxId;

  @override
  int get hashCode => Object.hash(id, taxId);

  @override
  String toString() => 'MerchantInfo(id: $id, name: $name, taxId: $taxId)';
}
