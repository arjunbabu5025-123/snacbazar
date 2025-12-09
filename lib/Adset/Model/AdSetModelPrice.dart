class AdSetModelPrice {
  final String id;
  final String months;
  final String adsettype;
  final String bannerPlace;
  final String price;
  final String created;

  AdSetModelPrice({
    required this.id,
    required this.months,
    required this.adsettype,
    required this.bannerPlace,
    required this.price,
    required this.created,
  });

  factory AdSetModelPrice.fromJson(Map<String, dynamic> json) {
    return AdSetModelPrice(
      id: json['id'] ?? '',
      months: json['months'] ?? '',
      adsettype: json['adsettype'] ?? '',
      bannerPlace: json['bannerPlace'] ?? '',
      price: json['price'] ?? '',
      created: json['created'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'months': months,
      'adsettype': adsettype,
      'bannerPlace': bannerPlace,
      'price': price,
      'created': created,
    };
  }
}
