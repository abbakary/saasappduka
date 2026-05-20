import 'bank_detail.dart';

class Company {
  final String id;
  final String name;
  final String? logo;
  final String? address;
  final String? physicalAddress;
  final String? phone;
  final String? email;
  final String? website;
  final String? vrnNo;
  final String? tinNo;
  final String? tinId;
  final String currency;
  final String currencySymbol;
  final String? authorisedSignatory;
  final List<BankDetail>? bankDetails;
  final List<String>? types; // Business types: retail, pharmacy, building, wholesale

  Company({
    required this.id,
    required this.name,
    this.logo,
    this.address,
    this.physicalAddress,
    this.phone,
    this.email,
    this.website,
    this.vrnNo,
    this.tinNo,
    this.tinId,
    required this.currency,
    required this.currencySymbol,
    this.authorisedSignatory,
    this.bankDetails,
    this.types,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'],
      name: json['name'],
      logo: json['logo'],
      address: json['address'],
      physicalAddress: json['physical_address'],
      phone: json['phone'],
      email: json['email'],
      website: json['website'],
      vrnNo: json['vrn_no'],
      tinNo: json['tin_no'],
      tinId: json['tin_id'],
      currency: json['currency'] ?? 'USD',
      currencySymbol: json['currency_symbol'] ?? r'$',
      authorisedSignatory: json['authorised_signatory'],
      bankDetails: (json['bank_details'] as List<dynamic>?)
          ?.map((e) => BankDetail.fromJson(e))
          .toList(),
      types: (json['types'] as List<dynamic>?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'address': address,
      'physical_address': physicalAddress,
      'phone': phone,
      'email': email,
      'website': website,
      'vrn_no': vrnNo,
      'tin_no': tinNo,
      'tin_id': tinId,
      'currency': currency,
      'currency_symbol': currencySymbol,
      'authorised_signatory': authorisedSignatory,
      'bank_details': bankDetails?.map((e) => e.toJson()).toList(),
      'types': types,
    };
  }
}
