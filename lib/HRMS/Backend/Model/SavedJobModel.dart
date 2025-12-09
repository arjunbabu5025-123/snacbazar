class SaveJobModel {
  final String jobId;
  final String jobTitle;
  final String jobCompany;
  final String jobSalary;
  final String jobAddress;
  final String jobExperience;
  final String jobVacancy;
  final String jobCreatedAt;

  SaveJobModel({
    required this.jobId,
    required this.jobTitle,
    required this.jobCompany,
    required this.jobSalary,
    required this.jobAddress,
    required this.jobExperience,
    required this.jobVacancy,
    required this.jobCreatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'job_id': jobId,
      'job_title': jobTitle,
      'company_name': jobCompany,
      'salary': jobSalary,
      'location': jobAddress,
      'experience': jobExperience,
      'vacancy': jobVacancy,
      'created_at': jobCreatedAt,
    };
  }

  factory SaveJobModel.fromMap(Map<String, dynamic> map) {
    return SaveJobModel(
      jobId: map['job_id'],
      jobTitle: map['job_title'],
      jobCompany: map['company_name'],
      jobSalary: map['salary'],
      jobAddress: map['location'],
      jobExperience: map['experience'],
      jobVacancy: map['vacancy'],
      jobCreatedAt: map['created_at'],
    );
  }
}
