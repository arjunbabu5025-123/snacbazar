class AdsetUploadResponseModel {
  final String id;
  final String userId;
  final String fullname;
  final String mobile;
  final String email;
  final String address;
  final String pincode;
  final String price;
  final String paymentStatus;
  final String gstNumber;
  final String companyName;
  final String bcategory;
  final String bannerPlace;
  final String state;
  final String district;
  final String adsettype;
  final String months;
  final String link;
  final String status;
  final String isRead;
  final String created;
  final String approvedDate;
  final String publishedDate;
  final String expiryDate;

  AdsetUploadResponseModel({
    required this.id,
    required this.userId,
    required this.fullname,
    required this.mobile,
    required this.email,
    required this.address,
    required this.pincode,
    required this.price,
    required this.paymentStatus,
    required this.gstNumber,
    required this.companyName,
    required this.bcategory,
    required this.bannerPlace,
    required this.state,
    required this.district,
    required this.adsettype,
    required this.months,
    required this.link,
    required this.status,
    required this.isRead,
    required this.created,
    required this.approvedDate,
    required this.publishedDate,
    required this.expiryDate,
  });

  factory AdsetUploadResponseModel.fromJson(Map<String, dynamic> json) {
    return AdsetUploadResponseModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      fullname: json['fullname'] ?? '',
      mobile: json['mobile'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      pincode: json['pincode'] ?? '',
      price: json['price'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
      gstNumber: json['gstNumber'] ?? '',
      companyName: json['companyName'] ?? '',
      bcategory: json['Bcategory'] ?? '',
      bannerPlace: json['bannerPlace'] ?? '',
      state: json['state'] ?? '',
      district: json['district'] ?? '',
      adsettype: json['adsettype'] ?? '',
      months: json['months'] ?? '',
      link: json['link'] ?? '',
      status: json['status'] ?? '',
      isRead: json['is_read'] ?? '',
      created: json['created'] ?? '',
      approvedDate: json['approvedDate'] ?? '',
      publishedDate: json['publishedDate'] ?? '',
      expiryDate: json['expiryDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'fullname': fullname,
      'mobile': mobile,
      'email': email,
      'address': address,
      'pincode': pincode,
      'price': price,
      'paymentStatus': paymentStatus,
      'gstNumber': gstNumber,
      'companyName': companyName,
      'Bcategory': bcategory,
      'bannerPlace': bannerPlace,
      'state': state,
      'district': district,
      'adsettype': adsettype,
      'months': months,
      'link': link,
      'status': status,
      'is_read': isRead,
      'created': created,
      'approvedDate': approvedDate,
      'publishedDate': publishedDate,
      'expiryDate': expiryDate,
    };
  }
}
