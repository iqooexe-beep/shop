class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.fatherName = '',
    this.address = '',
    this.areaId,
    this.areaName = '',
    required this.openingDue,
    required this.balance,
  });

  final int id;
  final String name;
  final String phone;
  final String fatherName;
  final String address;
  final int? areaId;
  final String areaName;
  final int openingDue;
  final int balance;

  factory Customer.fromMap(Map<String, Object?> map) => Customer(
    id: map['id'] as int,
    name: map['name'] as String,
    phone: (map['phone'] as String?) ?? '',
    fatherName: (map['father_name'] as String?) ?? '',
    address: (map['address'] as String?) ?? '',
    areaId: map['area_id'] as int?,
    areaName: (map['area_name'] as String?) ?? '',
    openingDue: (map['opening_due'] as int?) ?? 0,
    balance: (map['balance'] as int?) ?? 0,
  );
}

class Area {
  const Area({required this.id, required this.name, required this.customerCount});
  final int id;
  final String name;
  final int customerCount;
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.type,
    required this.amount,
    required this.note,
    required this.createdAt,
    required this.method,
  });

  final int id;
  final int customerId;
  final String customerName;
  final String type;
  final int amount;
  final String note;
  final DateTime createdAt;
  final String method;

  factory LedgerEntry.fromMap(Map<String, Object?> map) => LedgerEntry(
    id: map['id'] as int,
    customerId: map['customer_id'] as int,
    customerName: (map['customer_name'] as String?) ?? '',
    type: map['type'] as String,
    amount: map['amount'] as int,
    note: (map['note'] as String?) ?? '',
    createdAt: DateTime.parse(map['created_at'] as String),
    method: (map['method'] as String?) ?? '',
  );
}
