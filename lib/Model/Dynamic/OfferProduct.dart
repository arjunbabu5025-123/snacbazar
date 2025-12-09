
class Product {
  final String city;
  final String userId;
  final String businessId;
  final String productDiscount;
  final String productImage;

  Product({
    required this.city,
    required this.userId,
    required this.businessId,
    required this.productDiscount,
    required this.productImage,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      city: json['district'],
      userId: json['userId'],
      businessId: json['business_id'],
      productDiscount: json['product_discount'],
      productImage: json['product_image'],
    );
  }
}