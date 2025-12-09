class CategoryModelData {
  final String id;
  final String categoryName;

  CategoryModelData({
    required this.id,
    required this.categoryName,
  });

  factory CategoryModelData.fromJson(Map<String, dynamic> json) {
    return CategoryModelData(
      id: json['id'].toString(), // in case id is int from backend
      categoryName: json['categoryName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryName': categoryName,
    };
  }
}
