class Category {
  final String id;
  final String categoryName;
  final String categoryImage;
  final String parentCategory;
  final String haveChild;
  final String searchText;
  final String metaDescription;
  final String title;
  final String alt;

  Category({
    required this.id,
    required this.categoryName,
    required this.categoryImage,
    required this.parentCategory,
    required this.haveChild,
    required this.searchText,
    required this.metaDescription,
    required this.title,
    required this.alt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '', // Use empty string if null
      categoryName: json['category_name'] ?? '', // Use empty string if null
      categoryImage: json['category_image'] ?? '', // Use empty string if null
      parentCategory: json['parent_category'] ?? '0', // Default to '0' if null
      haveChild: json['have_child'] ?? '0', // Default to '0' if null
      searchText: json['search_text'] ?? '', // Use empty string if null
      metaDescription:
          json['Meta_Description'] ?? '', // Use empty string if null
      title: json['Title'] ?? '', // Use empty string if null
      alt: json['alt'] ?? '', // Use empty string if null
    );
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] ?? '',
      categoryName: map['category_name'] ?? '',
      categoryImage: map['category_image'] ?? '',
      parentCategory: map['parent_category'] ?? '0',
      haveChild: map['have_child'] ?? '0',
      searchText: map['search_text'] ?? '',
      metaDescription: map['Meta_Description'] ?? '',
      title: map['Title'] ?? '',
      alt: map['alt'] ?? '',
    );
  }
}
