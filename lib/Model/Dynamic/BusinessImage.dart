class BusinessImage {
  final String id;
  final String businessId;
  final String businessImage;
  final DateTime timeStamp;

  BusinessImage({
    required this.id,
    required this.businessId,
    required this.businessImage,
    required this.timeStamp,
  });

  factory BusinessImage.fromJson(Map<String, dynamic> json) {
    return BusinessImage(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      businessImage: json['business_image'] as String,
      timeStamp: DateTime.tryParse(json['time_stamp']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'business_image': businessImage,
      'time_stamp': timeStamp.toIso8601String(),
    };
  }
}

class BusinessService {
  String id;
  String businessId;
  String serviceId;
  String serviceName; // 🔓 editable
  String servicePrice; // 🔓 editable
  DateTime created;

  BusinessService({
    required this.id,
    required this.businessId,
    required this.serviceId,
    required this.serviceName,
    required this.servicePrice,
    required this.created,
  });

  factory BusinessService.fromJson(Map<String, dynamic> json) {
    return BusinessService(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      serviceId: json['service_id'] as String,
      serviceName: json['service_name'] as String,
      servicePrice: json['service_price'] as String,
      created: DateTime.tryParse(json['created']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'service_id': serviceId,
      'service_name': serviceName,
      'service_price': servicePrice,
      'created': created.toIso8601String(),
    };
  }
}

class BusinessProduct {
  String id;
  String businessId;
  String productId;
  String productName;
  String productDesc;
  String productMrp;
  String productDiscount;
  double productDiscountPrice;
  String productQuantity;
  String productImage;
  DateTime createdAt;

  BusinessProduct({
    required this.id,
    required this.businessId,
    required this.productId,
    required this.productName,
    required this.productDesc,
    required this.productMrp,
    required this.productDiscount,
    required this.productDiscountPrice,
    required this.productQuantity,
    required this.productImage,
    required this.createdAt,
  });

  factory BusinessProduct.fromJson(Map<String, dynamic> json) {
    return BusinessProduct(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      productDesc: json['product_desc'] as String,
      productMrp: json['product_mrp'] as String,
      productDiscount: json['product_discount'] as String,
      productDiscountPrice: _parseDouble(json['product_discount_price']),
      productQuantity: json['product_qunatity'] as String,
      productImage: json['product_image'] as String,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'product_id': productId,
      'product_name': productName,
      'product_desc': productDesc,
      'product_mrp': productMrp,
      'product_discount': productDiscount,
      'product_discount_price': productDiscountPrice,
      'product_qunatity': productQuantity,
      'product_image': productImage,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static double _parseDouble(dynamic value) {
    try {
      return double.parse(value.toString());
    } catch (_) {
      return 0.0;
    }
  }
}


class RatingCounts {
  final int zero;
  final int one;
  final int two;
  final int three;
  final int four;
  final int five;

  RatingCounts({
    required this.zero,
    required this.one,
    required this.two,
    required this.three,
    required this.four,
    required this.five,
  });

  factory RatingCounts.fromJson(Map<String, dynamic> json) {
    return RatingCounts(
      zero: json['0'] ?? 0,
      one: json['1'] ?? 0,
      two: json['2'] ?? 0,
      three: json['3'] ?? 0,
      four: json['4'] ?? 0,
      five: json['5'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '0': zero,
      '1': one,
      '2': two,
      '3': three,
      '4': four,
      '5': five,
    };
  }

  int get total => zero + one + two + three + four + five;
}

class ReviewModel {
  final String id;
  final String businessId;
  final String username;
  final String userid;
  final String review;
  final String businessOwnerReply;
  final double rating;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.businessId,
    required this.username,
    required this.userid,
    required this.review,
    required this.businessOwnerReply,
    required this.rating,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      businessId: json['business_id'] ?? '',
      username: json['username'] ?? '',
      userid: json['userid'] ?? '',
      review: json['review'] ?? '',
      businessOwnerReply: json['business_owner_reply'] ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '0.0') ?? 0.0,
      createdAt: DateTime.tryParse(json['create_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'username': username,
      'userid': userid,
      'review': review,
      'business_owner_reply': businessOwnerReply,
      'rating': rating.toString(),
      'create_at': createdAt.toIso8601String(),
    };
  }
}
