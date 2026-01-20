import 'package:intl/intl.dart';

enum PaymentStatus { pending, successful, failed }

enum PaymentMethod { mpesa, cash, bankTransfer }

class Sale {
  final String id;
  final DateTime dateTime;
  final List<SaleItem> items;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? customerPhone;
  final String? transactionRef;
  final String? debtorId;

  Sale({
    required this.id,
    required this.dateTime,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.customerPhone,
    this.transactionRef,
    this.debtorId,
  });

  String get formattedDate => DateFormat('dd MMM yyyy, HH:mm').format(dateTime);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateTime': dateTime.toIso8601String(),
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod.index,
      'paymentStatus': paymentStatus.index,
      'customerPhone': customerPhone,
      'transactionRef': transactionRef,
      'debtorId': debtorId,
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map, List<SaleItem> items) {
    return Sale(
      id: map['id'],
      dateTime: DateTime.parse(map['dateTime']),
      items: items,
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      paymentMethod: PaymentMethod.values[map['paymentMethod'] ?? 0],
      paymentStatus: PaymentStatus.values[map['paymentStatus'] ?? 0],
      customerPhone: map['customerPhone'],
      transactionRef: map['transactionRef'],
      debtorId: map['debtorId'],
    );
  }
}

class SaleItem {
  final String productId;
  final String productName;
  final String unitLabel;
  final double pricePerUnit;
  final int quantity;
  final double baseValue; // Value in base unit for stock deduction

  SaleItem({
    required this.productId,
    required this.productName,
    required this.unitLabel,
    required this.pricePerUnit,
    required this.quantity,
    required this.baseValue,
  });

  double get total => pricePerUnit * quantity;

  Map<String, dynamic> toMap(String saleId) {
    return {
      'saleId': saleId,
      'productId': productId,
      'productName': productName,
      'unitLabel': unitLabel,
      'pricePerUnit': pricePerUnit,
      'quantity': quantity,
      'baseValue': baseValue,
    };
  }

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      unitLabel: map['unitLabel'] ?? '',
      pricePerUnit: (map['pricePerUnit'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      baseValue: (map['baseValue'] ?? 1.0).toDouble(),
    );
  }
}
