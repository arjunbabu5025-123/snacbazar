class CampaignRecordResponse {
  bool status;
  String message;
  CampaignData data;

  CampaignRecordResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CampaignRecordResponse.fromJson(Map<String, dynamic> json) {
    return CampaignRecordResponse(
      status: json['status'],
      message: json['message'],
      data: CampaignData.fromJson(json['data']),
    );
  }
}

class CampaignData {
  List<Campaign> campaigns;
  List<User> users;

  CampaignData({
    required this.campaigns,
    required this.users,
  });

  factory CampaignData.fromJson(Map<String, dynamic> json) {
    return CampaignData(
      campaigns: List<Campaign>.from(
          json['campaigns'].map((x) => Campaign.fromJson(x))),
      users: List<User>.from(json['users'].map((x) => User.fromJson(x))),
    );
  }
}

class Campaign {
  String id;
  String campaignId;
  String businessId;
  String? clickedSrankId;
  String? callSrankId;
  String? enquirySrankId;
  String createdAt;

  Campaign({
    required this.id,
    required this.campaignId,
    required this.businessId,
    this.clickedSrankId,
    this.callSrankId,
    this.enquirySrankId,
    required this.createdAt,
  });

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: json['id'] ?? '',
      campaignId: json['campaign_id'] ?? '',
      businessId: json['business_id'] ?? '',
      clickedSrankId: json['clicked_srank_id'],
      callSrankId: json['call_srank_id'],
      enquirySrankId: json['enquiry_srank_id'],
      createdAt: json['created_at'] ?? '',
    );
  }
}

class User {
  String id;
  String srankId;
  String name;
  String mobile;
  String email;
  String password;
  String userType;
  String bussinessOwner;
  String activeStatus;
  String approved;
  String mobileOtp;
  String emailOtp;
  String signupAddress;
  String registerDate;
  String photo;
  String referCode;
  String referPoints;
  String? address;
  String? occupation;
  String? resume;
  String? gender;
  String? dob;
  String? maritalStatus;
  String? fcm;

  User({
    required this.id,
    required this.srankId,
    required this.name,
    required this.mobile,
    required this.email,
    required this.password,
    required this.userType,
    required this.bussinessOwner,
    required this.activeStatus,
    required this.approved,
    required this.mobileOtp,
    required this.emailOtp,
    required this.signupAddress,
    required this.registerDate,
    required this.photo,
    required this.referCode,
    required this.referPoints,
    this.address,
    this.occupation,
    this.resume,
    this.gender,
    this.dob,
    this.maritalStatus,
    this.fcm,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      srankId: json['srank_id'] ?? '',
      name: json['name'] ?? '',
      mobile: json['mobile'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      userType: json['user_type'] ?? '',
      bussinessOwner: json['bussiness_owner'] ?? '',
      activeStatus: json['active_status'] ?? '',
      approved: json['approved'] ?? '',
      mobileOtp: json['mobile_otp'] ?? '',
      emailOtp: json['email_otp'] ?? '',
      signupAddress: json['signupAddress'] ?? '',
      registerDate: json['register_date'] ?? '',
      photo: json['photo'] ?? '',
      referCode: json['refer_code'] ?? '',
      referPoints: json['refer_points'] ?? '0',
      address: json['address'],
      occupation: json['occupation'],
      resume: json['resume'],
      gender: json['gender'],
      dob: json['dob'],
      maritalStatus: json['marital_status'],
      fcm: json['fcm'],
    );
  }

}
