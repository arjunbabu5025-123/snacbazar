class BusinessProfile {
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
  final String? yearOfEstablished;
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
  final String? createdAt;
  final String? business_id;
  final String? monOpen;
  final String? tueOpen;
  final String? wedOpen;
  final String? thurOpen;
  final String? friOpen;
  final String? satOpen;
  final String? sunOpen;
  final String? monOpenTime;
  final String? tueOpenTime;
  final String? wedOpenTime;
  final String? thurOpenTime;
  final String? friOpenTime;
  final String? satOpenTime;
  final String? sunOpenTime;
  final String? monCloseTime;
  final String? tueCloseTime;
  final String? wedCloseTime;
  final String? thurCloseTime;
  final String? friCloseTime;
  final String? satCloseTime;
  final String? sunCloseTime;
  final String? customHours;
  final String? createDate;
  final String? distance;

  BusinessProfile({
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
    this.yearOfEstablished,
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
    this.createdAt,
    this.business_id,
    this.monOpen,
    this.tueOpen,
    this.wedOpen,
    this.thurOpen,
    this.friOpen,
    this.satOpen,
    this.sunOpen,
    this.monOpenTime,
    this.tueOpenTime,
    this.wedOpenTime,
    this.thurOpenTime,
    this.friOpenTime,
    this.satOpenTime,
    this.sunOpenTime,
    this.monCloseTime,
    this.tueCloseTime,
    this.wedCloseTime,
    this.thurCloseTime,
    this.friCloseTime,
    this.satCloseTime,
    this.sunCloseTime,
    this.customHours,
    this.createDate,
    this.distance,
  });

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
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
      yearOfEstablished: json['yearofeastablished'],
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
      createdAt: json['create_at'],
      business_id: json['business_id'],
      monOpen: json['mon_open_close_twentyfour'],
      tueOpen: json['tue_open_close_twenty'],
      wedOpen: json['wed_open_close_twenty'],
      thurOpen: json['thur_open_close_twenty'],
      friOpen: json['fri_open_close_twenty'],
      satOpen: json['sat_open_close_twenty'],
      sunOpen: json['sun_open_close_twenty'],
      monOpenTime: json['mon_opentime'],
      tueOpenTime: json['tue_opentime'],
      wedOpenTime: json['web_opentime'],
      thurOpenTime: json['thur_opentime'],
      friOpenTime: json['fri_opentime'],
      satOpenTime: json['sat_opentime'],
      sunOpenTime: json['sun_opentime'],
      monCloseTime: json['mon_closetime'],
      tueCloseTime: json['tue_closetime'],
      wedCloseTime: json['wed_closetime'],
      thurCloseTime: json['thur_closetime'],
      friCloseTime: json['fri_closetime'],
      satCloseTime: json['sat_closetime'],
      sunCloseTime: json['sun_closetime'],
      customHours: json['twentyhour_customtime'],
      createDate: json['createDate'],
      distance: json['distance'],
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
      'yearofeastablished': yearOfEstablished,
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
      'create_at': createdAt,
      'business_id': business_id,
      'mon_open_close_twentyfour': monOpen,
      'tue_open_close_twenty': tueOpen,
      'wed_open_close_twenty': wedOpen,
      'thur_open_close_twenty': thurOpen,
      'fri_open_close_twenty': friOpen,
      'sat_open_close_twenty': satOpen,
      'sun_open_close_twenty': sunOpen,
      'mon_opentime': monOpenTime,
      'tue_opentime': tueOpenTime,
      'web_opentime': wedOpenTime,
      'thur_opentime': thurOpenTime,
      'fri_opentime': friOpenTime,
      'sat_opentime': satOpenTime,
      'sun_opentime': sunOpenTime,
      'mon_closetime': monCloseTime,
      'tue_closetime': tueCloseTime,
      'wed_closetime': wedCloseTime,
      'thur_closetime': thurCloseTime,
      'fri_closetime': friCloseTime,
      'sat_closetime': satCloseTime,
      'sun_closetime': sunCloseTime,
      'twentyhour_customtime': customHours,
      'createDate': createDate,
      'distance': distance,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BusinessProfile &&
        other.id == id &&
        other.userId == userId &&
        other.businessId == businessId;
  }

  @override
  int get hashCode =>
      id.hashCode ^ userId.hashCode ^ businessId.hashCode;

}
