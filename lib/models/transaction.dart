import 'dart:convert';

class TransactionItem {
  final String id;
  final String productId;
  final String name;
  final String sku;
  final double quantity;
  final double price;
  final double costPrice;
  final double discount;
  final String? originalTransactionNumber;

  TransactionItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.sku,
    required this.quantity,
    required this.price,
    this.costPrice = 0,
    this.discount = 0,
    this.originalTransactionNumber,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id']?.toString() ?? '',
      productId: json['productId'] ?? json['product_id'] ?? '',
      name: json['name'] ?? json['productName'] ?? '',
      sku: json['sku'] ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? (json['unitPrice'] as num?)?.toDouble() ?? 0,
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? (json['cost_price'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? (json['discountPercent'] as num?)?.toDouble() ?? 0,
      originalTransactionNumber: json['original_transaction_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'sku': sku,
      'quantity': quantity,
      'price': price,
      'costPrice': costPrice,
      'discount': discount,
      'original_transaction_number': originalTransactionNumber,
    };
  }

  String get returnKey => productId.isNotEmpty ? productId : id;
}

class Transaction {
  final String id;
  final String companyId;
  final String transactionNumber;
  final String type;
  final String status;
  final String? customerId;
  final String? customerName;
  final List<TransactionItem> items;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double total;
  final String paymentMethod;
  final double amountPaid;
  final double amountDue;
  final String? cashierId;
  final String? cashierName;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.companyId,
    required this.transactionNumber,
    this.type = 'sale',
    this.status = 'completed',
    this.customerId,
    this.customerName,
    required this.items,
    required this.subtotal,
    this.discountAmount = 0,
    this.taxAmount = 0,
    required this.total,
    this.paymentMethod = 'cash',
    required this.amountPaid,
    this.amountDue = 0,
    this.cashierId,
    this.cashierName,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    List<TransactionItem> parsedItems = [];
    if (json['items'] is String) {
      try {
        final decoded = jsonDecode(json['items']);
        if (decoded is List) {
          parsedItems = decoded.map((item) => TransactionItem.fromJson(item)).toList();
        }
      } catch (_) {}
    } else if (json['items'] is List) {
      parsedItems = (json['items'] as List).map((item) => TransactionItem.fromJson(item)).toList();
    }

    // Handle UTC timezone correctly for Dart
    DateTime parsedDate;
    try {
      final dateStr = json['created_at'].toString();
      parsedDate = DateTime.parse(dateStr.endsWith('Z') ? dateStr : '${dateStr}Z').toLocal();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return Transaction(
      id: json['id'],
      companyId: json['company_id'],
      transactionNumber: json['transaction_number'],
      type: json['type'] ?? 'sale',
      status: json['status'] ?? 'completed',
      customerId: json['customer_id'],
      customerName: json['customer_name'],
      items: parsedItems,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['payment_method'] ?? 'cash',
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
      amountDue: (json['amount_due'] as num?)?.toDouble() ?? 0,
      cashierId: json['cashier_id'],
      cashierName: json['cashier_name'],
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'transaction_number': transactionNumber,
      'type': type,
      'status': status,
      'customer_id': customerId,
      'customer_name': customerName,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'total': total,
      'payment_method': paymentMethod,
      'amount_paid': amountPaid,
      'amount_due': amountDue,
      'cashier_id': cashierId,
      'cashier_name': cashierName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
