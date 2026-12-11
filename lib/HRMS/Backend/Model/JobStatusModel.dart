class JobApplicationModel {
  final int applicationId;
  final int jobId;
  final String companyName;
  final String jobTitle;
  final String jobseekerSrankId;
  final String appliedAt;
  final String status;
  final String employerSrankId;
  final String srankId;
  final String jobCategory;
  final String? nightShift;
  final String? dayShift;
  final String workLocationType;
  final String? paymentType;
  final String? incentiveValue;
  final String? additionalPerks;
  final String? otherPerks;
  final String qualification;
  final String gender;
  final String language;
  final String? otherLanguage;
  final String chargeFees;
  final String? chargeFeeAmount;
  final String candidateWayToContact;
  final String companyEmail;
  final String companyWhatsappNumber;
  final String? companyWebsite;
  final String? companyFacebook;
  final String? companyTwitter;
  final String? companyLinkedin;
  final String? companyInstagram;
  final String? companyYoutube;
  final String description;
  final String location;
  final String state;
  final String district;
  final String totalExperience;
  final int yearsOfExperience;
  final String monthlySalaryFrom;
  final String monthlySalaryTo;
  final String skills;
  final String? workingTime;
  final String jobType;
  final String? jobTime;
  final String? interviewTime;
  final String postedAt;
  final String applicationDeadline;
  final int totalApplications;
  final String contactPersonName;
  final String fullAddress;
  final int phoneNumber;
  final int noOfOpening;
  final String? createdAt;

  JobApplicationModel({
    required this.applicationId,
    required this.jobId,
    required this.companyName,
    required this.jobTitle,
    required this.jobseekerSrankId,
    required this.appliedAt,
    required this.status,
    required this.employerSrankId,
    required this.srankId,
    required this.jobCategory,
    this.nightShift,
    this.dayShift,
    required this.workLocationType,
    this.paymentType,
    this.incentiveValue,
    this.additionalPerks,
    this.otherPerks,
    required this.qualification,
    required this.gender,
    required this.language,
    this.otherLanguage,
    required this.chargeFees,
    this.chargeFeeAmount,
    required this.candidateWayToContact,
    required this.companyEmail,
    required this.companyWhatsappNumber,
    this.companyWebsite,
    this.companyFacebook,
    this.companyTwitter,
    this.companyLinkedin,
    this.companyInstagram,
    this.companyYoutube,
    required this.description,
    required this.location,
    required this.state,
    required this.district,
    required this.totalExperience,
    required this.yearsOfExperience,
    required this.monthlySalaryFrom,
    required this.monthlySalaryTo,
    required this.skills,
    this.workingTime,
    required this.jobType,
    this.jobTime,
    this.interviewTime,
    required this.postedAt,
    required this.applicationDeadline,
    required this.totalApplications,
    required this.contactPersonName,
    required this.fullAddress,
    required this.phoneNumber,
    required this.noOfOpening,
    this.createdAt,
  });

  factory JobApplicationModel.fromJson(Map<String, dynamic> json) {
    return JobApplicationModel(
      applicationId: json['application_id'] ?? 0,
      jobId: json['job_id'] ?? 0,
      companyName: json['company_name'] ?? '',
      jobTitle: json['job_title'] ?? '',
      jobseekerSrankId: json['jobseeker_srank_id'] ?? '',
      appliedAt: json['applied_at'] ?? '',
      status: json['status'] ?? '',
      employerSrankId: json['employer_srank_id'] ?? '',
      srankId: json['srank_id'] ?? '',
      jobCategory: json['jobCategory'] ?? '',
      nightShift: json['nightShift'],
      dayShift: json['dayShift'],
      workLocationType: json['workLocationtype'] ?? '',
      paymentType: json['paymentType'],
      incentiveValue: json['incentiveValue']?.toString(),
      additionalPerks: json['additionalPerks'],
      otherPerks: json['otherPerks'],
      qualification: json['qualification'] ?? '',
      gender: json['gender'] ?? '',
      language: json['language'] ?? '',
      otherLanguage: json['otherlanguage'],
      chargeFees: json['chargeFees'] ?? '',
      chargeFeeAmount: json['chargefeeAmount']?.toString(),
      candidateWayToContact: json['candidateWaytocontact'] ?? '',
      companyEmail: json['companyEmail'] ?? '',
      companyWhatsappNumber: json['companyWhatsappnumber'] ?? '',
      companyWebsite: json['companyWebsite'],
      companyFacebook: json['companyFacebook'],
      companyTwitter: json['companyTwitter'],
      companyLinkedin: json['companyLinkdin'],
      companyInstagram: json['companyInstagram'],
      companyYoutube: json['companyYoutube'],
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      state: json['state'] ?? '',
      district: json['district'] ?? '',
      totalExperience: json['total_experience'] ?? '',
      yearsOfExperience: json['years_of_experience'] ?? 0,
      monthlySalaryFrom: json['monthly_salary_from'] ?? '',
      monthlySalaryTo: json['monthly_salary_to'] ?? '',
      skills: json['skills'] ?? '',
      workingTime: json['wokingTime'],
      jobType: json['jobType'] ?? '',
      jobTime: json['jobtime'],
      interviewTime: json['interviewTime'],
      postedAt: json['postedAt'] ?? '',
      applicationDeadline: json['applicationDeadline'] ?? '',
      totalApplications: json['totalApplications'] ?? 0,
      contactPersonName: json['contactpersoname'] ?? '',
      fullAddress: json['fulladdress'] ?? '',
      phoneNumber: json['phonenumber'] ?? 0,
      noOfOpening: json['noofOpening'] ?? 0,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'application_id': applicationId,
      'job_id': jobId,
      'company_name': companyName,
      'job_title': jobTitle,
      'jobseeker_srank_id': jobseekerSrankId,
      'applied_at': appliedAt,
      'status': status,
      'employer_srank_id': employerSrankId,
      'srank_id': srankId,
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
      'description': description,
      'location': location,
      'state': state,
      'district': district,
      'total_experience': totalExperience,
      'years_of_experience': yearsOfExperience,
      'monthly_salary_from': monthlySalaryFrom,
      'monthly_salary_to': monthlySalaryTo,
      'skills': skills,
      'wokingTime': workingTime,
      'jobType': jobType,
      'jobtime': jobTime,
      'interviewTime': interviewTime,
      'postedAt': postedAt,
      'applicationDeadline': applicationDeadline,
      'totalApplications': totalApplications,
      'contactpersoname': contactPersonName,
      'fulladdress': fullAddress,
      'phonenumber': phoneNumber,
      'noofOpening': noOfOpening,
      'created_at': createdAt,
    };
  }
}
