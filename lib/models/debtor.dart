class Debtor {
  final String id;
  final String name;
  final double totalOwed;
  final DateTime lastDebtDate;
  final List<DebtRecord> records;

  Debtor({
    required this.id,
    required this.name,
    required this.totalOwed,
    required this.lastDebtDate,
    this.records = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'totalOwed': totalOwed,
      'lastDebtDate': lastDebtDate.toIso8601String(),
    };
  }

  factory Debtor.fromMap(Map<String, dynamic> map, List<DebtRecord> records) {
    return Debtor(
      id: map['id'],
      name: map['name'],
      totalOwed: (map['totalOwed'] ?? 0).toDouble(),
      lastDebtDate: DateTime.parse(map['lastDebtDate']),
      records: records,
    );
  }
}

class DebtRecord {
  final String id;
  final String debtorId;
  final String saleId;
  final double amount;
  final DateTime date;
  final bool isSettled;

  DebtRecord({
    required this.id,
    required this.debtorId,
    required this.saleId,
    required this.amount,
    required this.date,
    this.isSettled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'debtorId': debtorId,
      'saleId': saleId,
      'amount': amount,
      'date': date.toIso8601String(),
      'isSettled': isSettled ? 1 : 0,
    };
  }

  factory DebtRecord.fromMap(Map<String, dynamic> map) {
    return DebtRecord(
      id: map['id'],
      debtorId: map['debtorId'],
      saleId: map['saleId'],
      amount: (map['amount'] ?? 0).toDouble(),
      date: DateTime.parse(map['date']),
      isSettled: map['isSettled'] == 1,
    );
  }
}
