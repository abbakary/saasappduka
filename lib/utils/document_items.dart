/// Normalizes line items from API (snake_case / camelCase) for previews & tables.
class DocumentItems {
  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  /// One row for [DocumentPreview] / print views.
  static Map<String, dynamic> normalizeForPreviewRow(dynamic raw) {
    if (raw is! Map) {
      return {
        'name': '',
        'productName': '',
        'quantity': 0,
        'price': 0.0,
        'total': 0.0,
      };
    }
    final m = Map<String, dynamic>.from(raw);
    final name = (m['product_name'] ?? m['productName'] ?? m['name'] ?? '').toString();
    final qty = _toDouble(m['quantity'] ?? m['ordered_quantity'] ?? m['orderedQuantity'] ?? m['qty']);
    final price = _toDouble(m['unit_price'] ?? m['unitPrice'] ?? m['unit_cost'] ?? m['unitCost'] ?? m['price']);
    var total = _toDouble(m['total']);
    if (total == 0 && qty > 0 && price > 0) {
      total = qty * price;
    }
    return {
      'name': name,
      'productName': name,
      'quantity': qty,
      'price': price,
      'total': total,
      'unit': (m['unit'] ?? 'piece').toString(),
    };
  }

  static Map<String, dynamic> normalizePurchaseLine(dynamic raw) {
    if (raw is! Map) return {};
    final m = Map<String, dynamic>.from(raw);
    final productId = m['product_id'] ?? m['productId'];
    final sku = (m['sku'] ?? '').toString();
    final name = (m['product_name'] ?? m['productName'] ?? m['name'] ?? '').toString();
    final rawId = m['id'];
    final id = (rawId != null && rawId.toString().isNotEmpty && rawId.toString() != 'null')
        ? rawId.toString()
        : (productId != null && productId.toString().isNotEmpty && productId.toString() != 'null')
            ? productId.toString()
            : (sku.isNotEmpty ? sku : name);
    return {
      'id': id,
      'product_id': productId,
      'productName': name,
      'sku': sku,
      'orderedQuantity': _toDouble(m['ordered_quantity'] ?? m['orderedQuantity']),
      'receivedQuantity': _toDouble(m['received_quantity'] ?? m['receivedQuantity']),
      'unit': (m['unit'] ?? 'piece').toString(),
      'unitCost': _toDouble(m['unit_cost'] ?? m['unitCost']),
      'sellingPrice': _toDouble(m['selling_price'] ?? m['sellingPrice']),
      'total': _toDouble(m['total']),
    };
  }

  /// Key for [receiveOrderItems] maps; prefers line [id], then [product_id].
  static String purchaseLineReceiveKey(Map<String, dynamic> item, int index) {
    final idRaw = item['id'];
    if (idRaw != null) {
      final s = idRaw.toString();
      if (s.isNotEmpty && s != 'null') return s;
    }
    final pid = item['product_id'];
    if (pid != null) {
      final s = pid.toString();
      if (s.isNotEmpty && s != 'null') return s;
    }
    return 'line_$index';
  }
}
