
class DefaultBanner {
  final String? id;
  final String? userId;
  final String? fullname;
  final String? mobile;
  final String? email;
  final String? address;
  final String? pincode;
  final String? price;
  final String? paymentStatus;
  final String? gstNumber;
  final String? companyName;
  final String? bcategory;   // ✅ Correct mapping (capital B in JSON)
  final String? bannerPlace;
  final String? state;
  final String? district;
  final String? adsettype;
  final String? months;
  final String? link;
  final String? status;
  final String? isRead;
  final String? created;
  final String? approvedDate;
  final String? publishedDate;
  final String? expiryDate;

  DefaultBanner({
    this.id,
    this.userId,
    this.fullname,
    this.mobile,
    this.email,
    this.address,
    this.pincode,
    this.price,
    this.paymentStatus,
    this.gstNumber,
    this.companyName,
    this.bcategory,
    this.bannerPlace,
    this.state,
    this.district,
    this.adsettype,
    this.months,
    this.link,
    this.status,
    this.isRead,
    this.created,
    this.approvedDate,
    this.publishedDate,
    this.expiryDate,
  });

  factory DefaultBanner.fromJson(Map<String, dynamic> json) {
    return DefaultBanner(
      id: json['id']?.toString(),
      userId: json['userId']?.toString(),
      fullname: json['fullname']?.toString(),
      mobile: json['mobile']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      pincode: json['pincode']?.toString(),
      price: json['price']?.toString(),
      paymentStatus: json['paymentStatus']?.toString(),
      gstNumber: json['gstNumber']?.toString(),
      companyName: json['companyName']?.toString(),
      bcategory: json['Bcategory']?.toString(), // ✅ capital B handled
      bannerPlace: json['bannerPlace']?.toString(),
      state: json['state']?.toString(),
      district: json['district']?.toString(),
      adsettype: json['adsettype']?.toString(),
      months: json['months']?.toString(),
      link: json['link']?.toString(),
      status: json['status']?.toString(),
      isRead: json['is_read']?.toString(),
      created: json['created']?.toString(),
      approvedDate: json['approvedDate']?.toString(),
      publishedDate: json['publishedDate']?.toString(),
      expiryDate: json['expiryDate']?.toString(),
    );
  }
}