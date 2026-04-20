class CardTransaction {
  const CardTransaction({
    this.cardType,
    this.last4,
    this.entryType,
    this.authCode,
  });

  final String? cardType;
  final String? last4;
  final String? entryType;
  final String? authCode;

  factory CardTransaction.fromMap(Map<String, dynamic> map) {
    return CardTransaction(
      cardType: map['cardType'] as String?,
      last4: map['last4'] as String?,
      entryType: map['entryType'] as String?,
      authCode: map['authCode'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'cardType': cardType,
        'last4': last4,
        'entryType': entryType,
        'authCode': authCode,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardTransaction &&
          cardType == other.cardType &&
          last4 == other.last4 &&
          entryType == other.entryType &&
          authCode == other.authCode;

  @override
  int get hashCode => Object.hash(cardType, last4, entryType, authCode);

  @override
  String toString() =>
      'CardTransaction(cardType: $cardType, last4: $last4, entryType: $entryType, authCode: $authCode)';
}
