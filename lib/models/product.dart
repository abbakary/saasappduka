class Product {
  final String id;
  final String name;
  final String? sku;
  final String? description;
  final double price;
  final double? costPrice;
  final double quantity;
  final double? minStock;
  final String? unit;
  final String? categoryId;
  final String? imageUrl;
  final String? qrCode;
  final String? barcode;
  final String? businessType; // e.g., 'retail', 'pharmacy', 'building', 'wholesale'

  // Pharmacy fields
  final String? genericName;
  final String? dosage;
  final String? form;
  final bool requiresPrescription;
  final int unitsPerPack;
  final List<ProductBatch>? batches;

  Product({
    required this.id,
    required this.name,
    this.sku,
    this.description,
    required this.price,
    this.costPrice,
    required this.quantity,
    this.minStock,
    this.unit,
    this.categoryId,
    this.imageUrl,
    this.qrCode,
    this.barcode,
    this.businessType,
    this.genericName,
    this.dosage,
    this.form,
    this.requiresPrescription = false,
    this.unitsPerPack = 1,
    this.batches,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      sku: json['sku'],
      description: json['description'],
      price: (json['selling_price'] ?? json['price'] ?? 0).toDouble(),
      costPrice: (json['cost_price'] ?? 0).toDouble(),
      quantity: (json['quantity'] ?? 0).toDouble(),
      minStock: (json['min_stock'] ?? 0).toDouble(),
      unit: json['unit'],
      categoryId: json['category_id'],
      imageUrl: json['image_url'],
      qrCode: json['qr_code'],
      barcode: json['barcode'],
      businessType: json['business_type'],
      genericName: json['generic_name'],
      dosage: json['dosage'],
      form: json['form'],
      requiresPrescription: json['requires_prescription'] ?? false,
      unitsPerPack: json['units_per_pack'] ?? 1,
      batches: json['batches'] != null
          ? (json['batches'] as List).map((i) => ProductBatch.fromJson(i)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'description': description,
      'selling_price': price,
      'cost_price': costPrice,
      'quantity': quantity,
      'min_stock': minStock,
      'unit': unit,
      'category_id': categoryId,
      'image_url': imageUrl,
      'qr_code': qrCode,
      'barcode': barcode,
      'business_type': businessType,
      'generic_name': genericName,
      'dosage': dosage,
      'form': form,
      'requires_prescription': requiresPrescription,
      'units_per_pack': unitsPerPack,
      'batches': batches?.map((b) => b.toJson()).toList(),
    };
  }
}

class ProductBatch {
  final String id;
  final String productId;
  final String batchNumber;
  final DateTime expiryDate;
  final double quantity;

  ProductBatch({
    required this.id,
    required this.productId,
    required this.batchNumber,
    required this.expiryDate,
    required this.quantity,
  });

  factory ProductBatch.fromJson(Map<String, dynamic> json) {
    return ProductBatch(
      id: json['id'],
      productId: json['product_id'],
      batchNumber: json['batch_number'],
      expiryDate: DateTime.parse(json['expiry_date']),
      quantity: (json['quantity'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'batch_number': batchNumber,
      'expiry_date': expiryDate.toIso8601String(),
      'quantity': quantity,
    };
  }
}
