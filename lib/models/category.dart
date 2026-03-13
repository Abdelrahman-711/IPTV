class Category {
  final int categoryId;
  final String categoryName;
  final int parentId;

  Category({
    required this.categoryId,
    required this.categoryName,
    this.parentId = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: _parseInt(json['category_id']),
      categoryName: (json['category_name'] as String?) ?? '',
      parentId: _parseInt(json['parent_id']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'parent_id': parentId,
    };
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }
}
