class ShopConfig {
  final String shopName;
  final String ownerName;
  final String phoneNumber;
  final String? mpesaTill;
  final String? mpesaPaybill;
  final String? bankAccount;
  final String pin; // Simple PIN for login

  ShopConfig({
    required this.shopName,
    required this.ownerName,
    required this.phoneNumber,
    this.mpesaTill,
    this.mpesaPaybill,
    this.bankAccount,
    required this.pin,
  });

  Map<String, dynamic> toMap() {
    return {
      'shopName': shopName,
      'ownerName': ownerName,
      'phoneNumber': phoneNumber,
      'mpesaTill': mpesaTill,
      'mpesaPaybill': mpesaPaybill,
      'bankAccount': bankAccount,
      'pin': pin,
    };
  }

  factory ShopConfig.fromMap(Map<String, dynamic> map) {
    return ShopConfig(
      shopName: map['shopName'],
      ownerName: map['ownerName'],
      phoneNumber: map['phoneNumber'],
      mpesaTill: map['mpesaTill'],
      mpesaPaybill: map['mpesaPaybill'],
      bankAccount: map['bankAccount'],
      pin: map['pin'],
    );
  }
}
