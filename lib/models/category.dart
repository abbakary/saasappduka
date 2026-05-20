class Category {
  final String id;
  final String name;
  final String? description;
  final String? icon;
  final String? parentId; // For hierarchical categories

  Category({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.parentId,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      parentId: json['parent_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'parent_id': parentId,
    };
  }
}
