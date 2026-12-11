class JobModel {
  int jobId;
  String srankId;
  String companyName;
  String jobCategory;
  String nightShift;
  String dayShift;
  String workLocationType;
  String paymentType;
  String incentiveValue;
  String additionalPerks;
  String otherPerks;
  String qualification;
  String gender;
  String language;
  String otherLanguage;
  String chargeFees;
  String chargeFeeAmount;
  String candidateWayToContact;
  String companyEmail;
  String companyWhatsappNumber;
  String companyWebsite;
  String companyFacebook;
  String companyTwitter;
  String companyLinkedin;
  String companyInstagram;
  String companyYoutube;
  String jobTitle;
  String description;
  String location;
  String state;
  String district;
  String totalExperience;
  int yearsOfExperience;
  String monthlySalaryFrom;
  String monthlySalaryTo;
  String skills;
  String workingTime;
  String jobType;
  String jobTime;
  String interviewTime;
  DateTime postedAt;
  DateTime applicationDeadline;
  int totalApplications;
  String contactPersonName;
  String fullAddress;
  int phoneNumber;
  int noOfOpening;
  DateTime createdAt;
  int priority;

  JobModel({
    required this.jobId,
    required this.srankId,
    required this.companyName,
    required this.jobCategory,
    required this.nightShift,
    required this.dayShift,
    required this.workLocationType,
    required this.paymentType,
    required this.incentiveValue,
    required this.additionalPerks,
    required this.otherPerks,
    required this.qualification,
    required this.gender,
    required this.language,
    required this.otherLanguage,
    required this.chargeFees,
    required this.chargeFeeAmount,
    required this.candidateWayToContact,
    required this.companyEmail,
    required this.companyWhatsappNumber,
    required this.companyWebsite,
    required this.companyFacebook,
    required this.companyTwitter,
    required this.companyLinkedin,
    required this.companyInstagram,
    required this.companyYoutube,
    required this.jobTitle,
    required this.description,
    required this.location,
    required this.state,
    required this.district,
    required this.totalExperience,
    required this.yearsOfExperience,
    required this.monthlySalaryFrom,
    required this.monthlySalaryTo,
    required this.skills,
    required this.workingTime,
    required this.jobType,
    required this.jobTime,
    required this.interviewTime,
    required this.postedAt,
    required this.applicationDeadline,
    required this.totalApplications,
    required this.contactPersonName,
    required this.fullAddress,
    required this.phoneNumber,
    required this.noOfOpening,
    required this.createdAt,
    required this.priority,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      jobId: json['jobId'] ?? 0,
      srankId: json['srank_id'] ?? '',
      companyName: json['companyName'] ?? '',
      jobCategory: json['jobCategory'] ?? '',
      nightShift: json['nightShift'] ?? '',
      dayShift: json['dayShift'] ?? '',
      workLocationType: json['workLocationtype'] ?? '',
      paymentType: json['paymentType'] ?? '',
      incentiveValue: json['incentiveValue'] ?? '',
      additionalPerks: json['additionalPerks'] ?? '',
      otherPerks: json['otherPerks'] ?? '',
      qualification: json['qualification'] ?? '',
      gender: json['gender'] ?? '',
      language: json['language'] ?? '',
      otherLanguage: json['otherlanguage'] ?? '',
      chargeFees: json['chargeFees'] ?? '',
      chargeFeeAmount: json['chargefeeAmount'] ?? '',
      candidateWayToContact: json['candidateWaytocontact'] ?? '',
      companyEmail: json['companyEmail'] ?? '',
      companyWhatsappNumber: json['companyWhatsappnumber'] ?? '',
      companyWebsite: json['companyWebsite'] ?? '',
      companyFacebook: json['companyFacebook'] ?? '',
      companyTwitter: json['companyTwitter'] ?? '',
      companyLinkedin: json['companyLinkdin'] ?? '',
      companyInstagram: json['companyInstagram'] ?? '',
      companyYoutube: json['companyYoutube'] ?? '',
      jobTitle: json['jobTitle'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      state: json['state'] ?? '',
      district: json['district'] ?? '',
      totalExperience: json['totalExperience'] ?? '',
      yearsOfExperience: json['years_of_experience'] ?? 0,
      monthlySalaryFrom: json['monthly_salary_from'] ?? '',
      monthlySalaryTo: json['monthly_salary_to'] ?? '',
      skills: json['skills'] ?? '',
      workingTime: json['wokingTime'] ?? '',
      jobType: json['jobType'] ?? '',
      jobTime: json['jobtime'] ?? '',
      interviewTime: json['interviewTime'] ?? '',
      postedAt: DateTime.tryParse(json['postedAt'] ?? '') ?? DateTime.now(),
      applicationDeadline:
          DateTime.tryParse(json['applicationDeadline'] ?? '') ??
              DateTime.now(),
      totalApplications: json['totalApplications'] ?? 0,
      contactPersonName: json['contactpersoname'] ?? '',
      fullAddress: json['fulladdress'] ?? '',
      phoneNumber: json['phonenumber'] ?? 0,
      noOfOpening: json['noofOpening'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      priority: json['priority'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jobId': jobId,
      'srank_id': srankId,
      'companyName': companyName,
      'jobCategory': jobCategory,
      'nightShift': nightShift,
      'dayShift': dayShift,
      'workLocationtype': workLocationType,
      'paymentType': paymentType,
      'incentiveValue': incentiveValue,
      'additionalPerks': additionalPerks,
      'otherPerks': otherPerks,
      'qualification': qualification,
      'gender': gender,
      'language': language,
      'otherlanguage': otherLanguage,
      'chargeFees': chargeFees,
      'chargefeeAmount': chargeFeeAmount,
      'candidateWaytocontact': candidateWayToContact,
      'companyEmail': companyEmail,
      'companyWhatsappnumber': companyWhatsappNumber,
      'companyWebsite': companyWebsite,
      'companyFacebook': companyFacebook,
      'companyTwitter': companyTwitter,
      'companyLinkdin': companyLinkedin,
      'companyInstagram': companyInstagram,
      'companyYoutube': companyYoutube,
      'jobTitle': jobTitle,
      'description': description,
      'location': location,
      'state': state,
      'district': district,
      'totalExperience': totalExperience,
      'years_of_experience': yearsOfExperience,
      'monthly_salary_from': monthlySalaryFrom,
      'monthly_salary_to': monthlySalaryTo,
      'skills': skills,
      'wokingTime': workingTime,
      'jobType': jobType,
      'jobtime': jobTime,
      'interviewTime': interviewTime,
      'postedAt': postedAt.toIso8601String(),
      'applicationDeadline': applicationDeadline.toIso8601String(),
      'totalApplications': totalApplications,
      'contactpersoname': contactPersonName,
      'fulladdress': fullAddress,
      'phonenumber': phoneNumber,
      'noofOpening': noOfOpening,
      'created_at': createdAt.toIso8601String(),
      'priority': priority,
    };
  }
}
