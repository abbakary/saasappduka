class BankDetail {
  final String? id;
  final String bankName;
  final String accountName;
  final String accountNumber;
  final String? branchName;
  final String? swiftCode;
  final String? mobileMoneyName;
  final String? mobileMoneyNumber;
  final bool isPrimary;

  BankDetail({
    this.id,
    required this.bankName,
    required this.accountName,
    required this.accountNumber,
    this.branchName,
    this.swiftCode,
    this.mobileMoneyName,
    this.mobileMoneyNumber,
    this.isPrimary = false,
  });

  factory BankDetail.fromJson(Map<String, dynamic> json) {
    return BankDetail(
      id: json['id'],
      bankName: json['bank_name'] ?? '',
      accountName: json['account_name'] ?? '',
      accountNumber: json['account_number'] ?? '',
      branchName: json['branch_name'],
      swiftCode: json['swift_code'],
      mobileMoneyName: json['mobile_money_name'],
      mobileMoneyNumber: json['mobile_money_number'],
      isPrimary: json['is_primary'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bank_name': bankName,
      'account_name': accountName,
      'account_number': accountNumber,
      'branch_name': branchName,
      'swift_code': swiftCode,
      'mobile_money_name': mobileMoneyName,
      'mobile_money_number': mobileMoneyNumber,
      'is_primary': isPrimary,
    };
  }
}
