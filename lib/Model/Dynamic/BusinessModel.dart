class BusinessModel {
  final String? id;
  final String? userId;
  final String? businessId;
  final String? businessType;
  final String? businessHours;
  final String? businessCategoryId;
  final String? businessCategoryName;
  final String? businessSubCategoryId;
  final String? businessSubCategoryName;
  final String? businessName;
  final String? businessImage;
  final String? email;
  final String? emailVerifed;
  final String? pincode;
  final String? area;
  final String? district;
  final String? state;
  final String? mobileNumber;
  final String? contactPersonName;
  final String? whatsappNumber;
  final String? landlineCode;
  final String? landlineNumber;
  final String? fullAddress;
  final String? gpsLatitude;
  final String? gpsLongitude;
  final String? gpsAddress;
  final String? website;
  final String? rating;
  final String? totalUserRating;
  final String? tagLine;
  final String? description;
  final String? logistry;
  final String? logistryRange;
  final String? yearOfEstablishment;
  final String? facebookLink;
  final String? whatsappLink;
  final String? instagramLink;
  final String? twitterLink;
  final String? linkedinLink;
  final String? brochure;
  final String? modePayment;
  final String? gstin;
  final String? status;
  final String? deviceId;
  final String? createAt;

  BusinessModel({
    this.id,
    this.userId,
    this.businessId,
    this.businessType,
    this.businessHours,
    this.businessCategoryId,
    this.businessCategoryName,
    this.businessSubCategoryId,
    this.businessSubCategoryName,
    this.businessName,
    this.businessImage,
    this.email,
    this.emailVerifed,
    this.pincode,
    this.area,
    this.district,
    this.state,
    this.mobileNumber,
    this.contactPersonName,
    this.whatsappNumber,
    this.landlineCode,
    this.landlineNumber,
    this.fullAddress,
    this.gpsLatitude,
    this.gpsLongitude,
    this.gpsAddress,
    this.website,
    this.rating,
    this.totalUserRating,
    this.tagLine,
    this.description,
    this.logistry,
    this.logistryRange,
    this.yearOfEstablishment,
    this.facebookLink,
    this.whatsappLink,
    this.instagramLink,
    this.twitterLink,
    this.linkedinLink,
    this.brochure,
    this.modePayment,
    this.gstin,
    this.status,
    this.deviceId,
    this.createAt,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'],
      userId: json['userId'],
      businessId: json['businessId'],
      businessType: json['business_type'],
      businessHours: json['business_hours'],
      businessCategoryId: json['businessCategoryId'],
      businessCategoryName: json['businessCategoryName'],
      businessSubCategoryId: json['businesssubCategoryId'],
      businessSubCategoryName: json['businessSubCategoryName'],
      businessName: json['businessName'],
      businessImage: json['businessImage'],
      email: json['email'],
      emailVerifed: json['email_verified'],
      pincode: json['pincode'],
      area: json['area'],
      district: json['district'],
      state: json['state'],
      mobileNumber: json['mobileNumber'],
      contactPersonName: json['contactpersonname'],
      whatsappNumber: json['whatsappNumber'],
      landlineCode: json['landlineCode'],
      landlineNumber: json['landlineNumber'],
      fullAddress: json['fullAddress'],
      gpsLatitude: json['gpslatitude'],
      gpsLongitude: json['gpslongitude'],
      gpsAddress: json['gpsaddress'],
      website: json['website'],
      rating: json['rating'],
      totalUserRating: json['totalUserRating'],
      tagLine: json['tagLine'],
      description: json['Description'],
      logistry: json['logistry'],
      logistryRange: json['logistry_range'],
      yearOfEstablishment: json['yearofeastablished'],
      facebookLink: json['facebook_link'],
      whatsappLink: json['whatsapp_link'],
      instagramLink: json['instagram_link'],
      twitterLink: json['twitter_link'],
      linkedinLink: json['linkdin_link'],
      brochure: json['brouchre'],
      modePayment: json['modePayment'],
      gstin: json['gstin'],
      status: json['status'],
      deviceId: json['deviceId'],
      createAt: json['create_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'businessId': businessId,
      'business_type': businessType,
      'business_hours': businessHours,
      'businessCategoryId': businessCategoryId,
      'businessCategoryName': businessCategoryName,
      'businesssubCategoryId': businessSubCategoryId,
      'businessSubCategoryName': businessSubCategoryName,
      'businessName': businessName,
      'businessImage': businessImage,
      'email': email,
      'email_verified':emailVerifed,
      'pincode': pincode,
      'area': area,
      'district': district,
      'state': state,
      'mobileNumber': mobileNumber,
      'contactpersonname': contactPersonName,
      'whatsappNumber': whatsappNumber,
      'landlineCode': landlineCode,
      'landlineNumber': landlineNumber,
      'fullAddress': fullAddress,
      'gpslatitude': gpsLatitude,
      'gpslongitude': gpsLongitude,
      'gpsaddress': gpsAddress,
      'website': website,
      'rating': rating,
      'totalUserRating': totalUserRating,
      'tagLine': tagLine,
      'Description': description,
      'logistry': logistry,
      'logistry_range': logistryRange,
      'yearofeastablished': yearOfEstablishment,
      'facebook_link': facebookLink,
      'whatsapp_link': whatsappLink,
      'instagram_link': instagramLink,
      'twitter_link': twitterLink,
      'linkdin_link': linkedinLink,
      'brouchre': brochure,
      'modePayment': modePayment,
      'gstin': gstin,
      'status': status,
      'deviceId': deviceId,
      'create_at': createAt,
    };
  }
}
