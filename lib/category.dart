class Category {
  final int? id;
  final String name;
  final String title;
  final String description;
  final String icon;

  Category({
    this.id,
    required this.name,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      icon: map['icon'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'title': title,
      'description': description,
      'icon': icon,
    };
  }
}
