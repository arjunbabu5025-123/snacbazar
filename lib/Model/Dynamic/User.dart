class User {
  final String id;
  final String srankId;
  final String name;
  final String mobile;
  final String email;
  final String password;
  final String userType;
  final String bussinessOwner;
  final String activeStatus;
  final String approved;
  final String mobileOtp;
  final String emailOtp;
  final String signupAddress;
  final String registerDate;
  final String referCode;
  final String referPoints;
  final String address;
  final String occupation;
  final String resume;
  final String profilePicture;
  final String fcm;

  // ✅ Newly added
  final String gender;
  final String dob;
  final String maritalStatus;

  // ✅ Newly added field
  final String emailVerifiedAt;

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
    required this.referCode,
    required this.referPoints,
    required this.address,
    required this.occupation,
    required this.resume,
    required this.profilePicture,
    required this.fcm,
    required this.gender,
    required this.dob,
    required this.maritalStatus,
    required this.emailVerifiedAt, // ✅
  });

  /// ✅ Factory for API Response
  factory User.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return User(
      id: data['id'] ?? '',
      srankId: data['srank_id'] ?? '',
      name: data['name'] ?? '',
      mobile: data['mobile'] ?? '',
      email: data['email'] ?? '',
      password: data['password'] ?? '',
      userType: data['user_type'] ?? '',
      bussinessOwner: data['bussiness_owner'] ?? '',
      activeStatus: data['active_status'] ?? '',
      approved: data['approved'] ?? '',
      mobileOtp: data['mobile_otp'] ?? '',
      emailOtp: data['email_otp'] ?? '',
      signupAddress: data['signupAddress'] ?? '',
      registerDate: data['register_date'] ?? '',
      referCode: data['refer_code'] ?? '',
      referPoints: data['refer_points'] ?? '',
      address: data['address'] ?? '',
      occupation: data['occupation'] ?? '',
      resume: data['resume'] ?? '',
      profilePicture: data['profilePicture'] ?? '',
      fcm: data['fcm'] ?? '',
      gender: data['gender'] ?? '',
      dob: data['dob'] ?? '',
      maritalStatus: data['marital_status'] ?? '',
      emailVerifiedAt: data['email_verified_at'] ?? '', // ✅
    );
  }

  /// ✅ To send back to API
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "srank_id": srankId,
      "name": name,
      "mobile": mobile,
      "email": email,
      "password": password,
      "user_type": userType,
      "bussiness_owner": bussinessOwner,
      "active_status": activeStatus,
      "approved": approved,
      "mobile_otp": mobileOtp,
      "email_otp": emailOtp,
      "signupAddress": signupAddress,
      "register_date": registerDate,
      "refer_code": referCode,
      "refer_points": referPoints,
      "address": address,
      "occupation": occupation,
      "resume": resume,
      "profilePicture": profilePicture,
      "fcm": fcm,
      "gender": gender,
      "dob": dob,
      "marital_status": maritalStatus,
      "email_verified_at": emailVerifiedAt, // ✅
    };
  }

  /// ✅ For SQLite Save
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "srank_id": srankId,
      "name": name,
      "mobile": mobile,
      "email": email,
      "password": password,
      "user_type": userType,
      "bussiness_owner": bussinessOwner,
      "active_status": activeStatus,
      "approved": approved,
      "mobile_otp": mobileOtp,
      "email_otp": emailOtp,
      "signup_address": signupAddress,
      "register_date": registerDate,
      "refer_code": referCode,
      "refer_points": referPoints,
      "address": address,
      "occupation": occupation,
      "resume": resume,
      "profile_picture": profilePicture,
      "fcm": fcm,
      "gender": gender,
      "dob": dob,
      "marital_status": maritalStatus,
      "email_verified_at": emailVerifiedAt, // ✅
    };
  }

  /// ✅ From SQLite Read
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      srankId: map['srank_id'] ?? '',
      name: map['name'] ?? '',
      mobile: map['mobile'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      userType: map['user_type'] ?? '',
      bussinessOwner: map['bussiness_owner'] ?? '',
      activeStatus: map['active_status'] ?? '',
      approved: map['approved'] ?? '',
      mobileOtp: map['mobile_otp'] ?? '',
      emailOtp: map['email_otp'] ?? '',
      signupAddress: map['signup_address'] ?? '',
      registerDate: map['register_date'] ?? '',
      referCode: map['refer_code'] ?? '',
      referPoints: map['refer_points'] ?? '',
      address: map['address'] ?? '',
      occupation: map['occupation'] ?? '',
      resume: map['resume'] ?? '',
      profilePicture: map['profile_picture'] ?? '',
      fcm: map['fcm'] ?? '',
      gender: map['gender'] ?? '',
      dob: map['dob'] ?? '',
      maritalStatus: map['marital_status'] ?? '',
      emailVerifiedAt: map['email_verified_at'] ?? '', // ✅
    );
  }
}
