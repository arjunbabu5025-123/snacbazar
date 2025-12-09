import 'dart:convert';

class JobSeekerProfile {
  final int? id;
  final String srankId; // Required, as per your request
  final String? fullName;
  final String? email;
  final String? phoneNo;
  final String? whatsappNo;
  final String? dob;
  final String? gender;
  final String? education;
  final String? experience;
  final int? yearsExperience;
  final String? currentlyWorking;
  final String? jobTitle;
  final String? companyName;
  final int? monthlySalary;
  final String? candidateSkills;
  final String? preferredState;
  final String? preferredDistrict;
  final String? preferredCity;
  final String? resumeFile;
  final String? profilePicture;
  final String? languagesKnown;
  final String? otherLanguages;
  final List<String>? preferredLocation;
  final String? createdAt;
  final String? updatedAt;

  JobSeekerProfile({
    this.id,
    required this.srankId,
    this.fullName,
    this.email,
    this.phoneNo,
    this.whatsappNo,
    this.dob,
    this.gender,
    this.education,
    this.experience,
    this.yearsExperience,
    this.currentlyWorking,
    this.jobTitle,
    this.companyName,
    this.monthlySalary,
    this.candidateSkills,
    this.preferredState,
    this.preferredDistrict,
    this.preferredCity,
    this.resumeFile,
    this.profilePicture,
    this.languagesKnown,
    this.otherLanguages,
    this.preferredLocation,
    this.createdAt,
    this.updatedAt,
  });

  factory JobSeekerProfile.fromJson(Map<String, dynamic> json) {
    return JobSeekerProfile(
      id: json['id'],
      srankId: json['srank_id'] ?? '',
      fullName: json['full_name'],
      email: json['email'],
      phoneNo: json['phone_no'],
      whatsappNo: json['whatsapp_no'],
      dob: json['dob'],
      gender: json['gender'],
      education: json['education'],
      experience: json['experience'],
      yearsExperience: json['years_experience'],
      currentlyWorking: json['currently_working'],
      jobTitle: json['job_title'],
      companyName: json['company_name'],
      monthlySalary: json['monthly_salary'],
      candidateSkills: json['candidate_skills'],
      preferredState: json['preferred_state'],
      preferredDistrict: json['preferred_district'],
      preferredCity: json['preferred_city'],
      resumeFile: json['resume_file'],
      profilePicture: json['profile_picture'],
      languagesKnown: json['languages_known'],
      otherLanguages: json['other_languages'],
      preferredLocation: (json['preferred_location'] != null &&
          json['preferred_location'] is String)
          ? List<String>.from(jsonDecode(json['preferred_location']))
          : null,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'srank_id': srankId,
      'full_name': fullName,
      'email': email,
      'phone_no': phoneNo,
      'whatsapp_no': whatsappNo,
      'dob': dob,
      'gender': gender,
      'education': education,
      'experience': experience,
      'years_experience': yearsExperience,
      'currently_working': currentlyWorking,
      'job_title': jobTitle,
      'company_name': companyName,
      'monthly_salary': monthlySalary,
      'candidate_skills': candidateSkills,
      'preferred_state': preferredState,
      'preferred_district': preferredDistrict,
      'preferred_city': preferredCity,
      'resume_file': resumeFile,
      'profile_picture': profilePicture,
      'languages_known': languagesKnown,
      'other_languages': otherLanguages,
      'preferred_location': preferredLocation != null
          ? jsonEncode(preferredLocation)
          : null,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
