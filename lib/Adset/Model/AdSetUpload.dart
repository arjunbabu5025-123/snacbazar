class AdsetUploadModel {
  final String userId;
  final String fullname;
  final String mobile;
  final String email;
  final String address;
  final String pincode;
  final String gstNumber;
  final String companyName;
  final String bcategory;
  final String state;
  final String district;
  final String adsettype;
  final String months;
  final String bannerPlace;
  final String price;

  // Optional: image file path if needed
  final String? imagePath;

  AdsetUploadModel({
    required this.userId,
    required this.fullname,
    required this.mobile,
    required this.email,
    required this.address,
    required this.pincode,
    required this.gstNumber,
    required this.companyName,
    required this.bcategory,
    required this.state,
    required this.district,
    required this.adsettype,
    required this.months,
    required this.bannerPlace,
    required this.price,
    this.imagePath,
  });

  Map<String, String> toMap() {
    return {
      'userId': userId,
      'fullname': fullname,
      'mobile': mobile,
      'email': email,
      'address': address,
      'pincode': pincode,
      'gstNumber': gstNumber,
      'companyName': companyName,
      'Bcategory': bcategory,
      'state': state,
      'district': district,
      'adsettype': adsettype,
      'months': months,
      'bannerPlace': bannerPlace,
      'price': price,
    };
  }
}
