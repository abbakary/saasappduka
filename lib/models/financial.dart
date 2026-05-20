class StaffSalary {
  final String id;
  final String companyId;
  final String staffId;
  final String staffName;
  final double amount;
  final DateTime paymentDate;
  final String paymentMethod;
  final String status;
  final String month;
  final String? notes;
  final DateTime createdAt;

  StaffSalary({
    required this.id,
    required this.companyId,
    required this.staffId,
    required this.staffName,
    required this.amount,
    required this.paymentDate,
    this.paymentMethod = 'cash',
    this.status = 'paid',
    required this.month,
    this.notes,
    required this.createdAt,
  });

  factory StaffSalary.fromJson(Map<String, dynamic> json) {
    return StaffSalary(
      id: json['id'],
      companyId: json['company_id'],
      staffId: json['staff_id'],
      staffName: json['staff_name'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paymentDate: DateTime.parse(json['payment_date'].toString().endsWith('Z') ? json['payment_date'] : '${json['payment_date']}Z').toLocal(),
      paymentMethod: json['payment_method'] ?? 'cash',
      status: json['status'] ?? 'paid',
      month: json['month'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at'].toString().endsWith('Z') ? json['created_at'] : '${json['created_at']}Z').toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staff_id': staffId,
      'staff_name': staffName,
      'amount': amount,
      'payment_date': paymentDate.toIso8601String(),
      'payment_method': paymentMethod,
      'status': status,
      'month': month,
      'notes': notes,
    };
  }
}

class Expenditure {
  final String id;
  final String companyId;
  final String category;
  final double amount;
  final DateTime date;
  final String paymentMethod;
  final String? description;
  final String? referenceNumber;
  final DateTime createdAt;

  Expenditure({
    required this.id,
    required this.companyId,
    required this.category,
    required this.amount,
    required this.date,
    this.paymentMethod = 'cash',
    this.description,
    this.referenceNumber,
    required this.createdAt,
  });

  factory Expenditure.fromJson(Map<String, dynamic> json) {
    return Expenditure(
      id: json['id'],
      companyId: json['company_id'],
      category: json['category'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.parse(json['date'].toString().endsWith('Z') ? json['date'] : '${json['date']}Z').toLocal(),
      paymentMethod: json['payment_method'] ?? 'cash',
      description: json['description'],
      referenceNumber: json['reference_number'],
      createdAt: DateTime.parse(json['created_at'].toString().endsWith('Z') ? json['created_at'] : '${json['created_at']}Z').toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'amount': amount,
      'date': date.toIso8601String(),
      'payment_method': paymentMethod,
      'description': description,
      'reference_number': referenceNumber,
    };
  }
}
