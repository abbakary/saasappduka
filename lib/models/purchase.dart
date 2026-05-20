import '../utils/document_items.dart';

class Supplier {
  final String id;
  final String name;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? address;
  final double currentDebt;

  Supplier({
    required this.id,
    required this.name,
    this.contactPerson,
    this.phone,
    this.email,
    this.address,
    required this.currentDebt,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      name: json['name'],
      contactPerson: json['contact_person'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      currentDebt: (json['current_debt'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
      'address': address,
      'current_debt': currentDebt,
    };
  }
}

class PurchaseOrder {
  final String id;
  final String orderNumber;
  final String supplierId;
  final String supplierName;
  final String status;
  final List<dynamic> items;
  final double total;
  final DateTime createdAt;

  PurchaseOrder({
    required this.id,
    required this.orderNumber,
    required this.supplierId,
    required this.supplierName,
    required this.status,
    required this.items,
    required this.total,
    required this.createdAt,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return PurchaseOrder(
      id: json['id'],
      orderNumber: json['order_number'],
      supplierId: json['supplier_id'],
      supplierName: json['supplier_name'],
      status: json['status'],
      items: rawItems.map((e) {
        if (e is Map<String, dynamic>) {
          return DocumentItems.normalizePurchaseLine(e);
        }
        if (e is Map) {
          return DocumentItems.normalizePurchaseLine(Map<String, dynamic>.from(e));
        }
        return <String, dynamic>{};
      }).toList(),
      total: (json['total'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
