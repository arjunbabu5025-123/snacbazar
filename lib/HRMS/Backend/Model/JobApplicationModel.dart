class JobSeekerDetails {
  final String srankId;
  final String fullName;
  final String email;
  final String phoneNo;
  final int yearsExperience;
  final String whatsappNo;
  final String resumeFile;

  JobSeekerDetails({
    required this.srankId,
    required this.fullName,
    required this.email,
    required this.phoneNo,
    required this.yearsExperience,
    required this.whatsappNo,
    required this.resumeFile,
  });

  factory JobSeekerDetails.fromJson(Map<String, dynamic> json) {
    return JobSeekerDetails(
      srankId: json['srank_id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phoneNo: json['phone_no'] ?? '',
      yearsExperience: json['years_experience'] ?? 0,
      whatsappNo: json['whatsapp_no'] ?? '',
      resumeFile: json['resume_file'] ?? '',
    );
  }
}

class JobApplicationModel {
  final int applicationId;
  final int jobId;
  final String companyName;
  final String jobTitle;
  final String jobSeekerSrankId;
  final String appliedAt;
  final String status;
  final String employerSrankId;
  final JobSeekerDetails jobSeekerDetails;

  JobApplicationModel({
    required this.applicationId,
    required this.jobId,
    required this.companyName,
    required this.jobTitle,
    required this.jobSeekerSrankId,
    required this.appliedAt,
    required this.status,
    required this.employerSrankId,
    required this.jobSeekerDetails,
  });

  factory JobApplicationModel.fromJson(Map<String, dynamic> json) {
    return JobApplicationModel(
      applicationId: json['application_id'] ?? 0,
      jobId: json['job_id'] ?? 0,
      companyName: json['company_name'] ?? '',
      jobTitle: json['job_title'] ?? '',
      jobSeekerSrankId: json['jobseeker_srank_id'] ?? '',
      appliedAt: json['applied_at'] ?? '',
      status: json['status'] ?? '',
      employerSrankId: json['employer_srank_id'] ?? '',
      jobSeekerDetails:
          JobSeekerDetails.fromJson(json['jobseeker_details'] ?? {}),
    );
  }
}
