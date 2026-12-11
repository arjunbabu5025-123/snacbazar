class EnquiryNotificationModel {
  final String id;
  final String businessID;
  final String businessCategoryId;
  final String senderId;
  final String userid;
  final String businessmail;
  final String enquiry;
  final String businessnumber;
  final String businessName;
  final String businesscategoryName;
  final String opentime;
  final String? closetime;
  final String createdtime;
  final String enquiryToken;
  final String status;
  final String name;
  final String email;
  final String mobile;

  EnquiryNotificationModel({
    required this.id,
    required this.businessID,
    required this.businessCategoryId,
    required this.senderId,
    required this.userid,
    required this.businessmail,
    required this.enquiry,
    required this.businessnumber,
    required this.businessName,
    required this.businesscategoryName,
    required this.opentime,
    this.closetime,
    required this.createdtime,
    required this.enquiryToken,
    required this.status,
    required this.name,
    required this.email,
    required this.mobile,
  });

  factory EnquiryNotificationModel.fromJson(Map<String, dynamic> json) {
    return EnquiryNotificationModel(
      id: json['id'] ?? '',
      businessID: json['businessID'] ?? '',
      businessCategoryId: json['businessCategoryId'] ?? '',
      senderId: json['senderId'] ?? '',
      userid: json['userid'] ?? '',
      businessmail: json['businessmail'] ?? '',
      enquiry: json['enquiry'] ?? '',
      businessnumber: json['businessnumber'] ?? '',
      businessName: json['businessName'] ?? '',
      businesscategoryName: json['businesscategoryName'] ?? '',
      opentime: json['opentime'] ?? '',
      closetime: json['closetime'] == "null" ? null : json['closetime'],
      createdtime: json['createdtime'] ?? '',
      enquiryToken: json['enquiryToken'] ?? '',
      status: json['status'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessID': businessID,
      'businessCategoryId': businessCategoryId,
      'senderId': senderId,
      'userid': userid,
      'businessmail': businessmail,
      'enquiry': enquiry,
      'businessnumber': businessnumber,
      'businessName': businessName,
      'businesscategoryName': businesscategoryName,
      'opentime': opentime,
      'closetime': closetime ?? "null",
      'createdtime': createdtime,
      'enquiryToken': enquiryToken,
      'status': status,
      'name': name,
      'email': email,
      'mobile': mobile,
    };
  }
}
