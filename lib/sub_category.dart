class SubCategory {
  final int? id;
  final int categoryId;
  final String? categoryName;
  final String name;
  final String title;
  final String description;
  final String imageUrl;

  SubCategory({
    this.id,
    required this.categoryId,
    this.categoryName,
    required this.name,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  factory SubCategory.fromMap(Map<String, Object?> map) {
    return SubCategory(
      id: map['id'] as int?,
      categoryId: map['categoryId'] as int,
      categoryName: map.containsKey('categoryName')
          ? map['categoryName'] as String?
          : null,
      name: map['name'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      imageUrl: map['imageUrl'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'categoryId': categoryId,
      'name': name,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
