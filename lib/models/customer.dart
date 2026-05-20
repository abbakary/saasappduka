class Customer {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? taxId;
  final String? vrnNo;
  final String? region;
  final String? city;
  final double creditLimit;
  final double currentDebt;

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.taxId,
    this.vrnNo,
    this.region,
    this.city,
    required this.creditLimit,
    required this.currentDebt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      address: json['physical_address'] ?? json['address'],
      taxId: json['tax_id'],
      vrnNo: json['vrn_no'],
      region: json['region'],
      city: json['city'],
      creditLimit: (json['credit_limit'] ?? 0).toDouble(),
      currentDebt: (json['current_debt'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'physical_address': address,
      'tax_id': taxId,
      'vrn_no': vrnNo,
      'region': region,
      'city': city,
      'credit_limit': creditLimit,
      'current_debt': currentDebt,
    };
  }
}
