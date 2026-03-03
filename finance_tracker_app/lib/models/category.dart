class Category {
  final String id;
  final String name;
  final String type;
  final String? color;
  final String? icon;
  final bool isSystem;

  Category({
    required this.id,
    required this.name,
    required this.type,
    this.color,
    this.icon,
    required this.isSystem,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      color: json['color'],
      icon: json['icon'],
      isSystem: json['isSystem'] ?? false,
    );
  }
}
