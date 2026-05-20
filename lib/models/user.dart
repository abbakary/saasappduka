class User {
  final String id;
  final String email;
  final String name;
  final String? companyId;
  final String role;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.companyId,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      companyId: json['company_id'],
      role: json['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'company_id': companyId,
      'role': role,
    };
  }
}
