class SrankBazaarStats {
  final String status;
  final String date;
  final int totalNonZeroCounts;
  final StatsData data;
  final List<String> messages;

  SrankBazaarStats({
    required this.status,
    required this.date,
    required this.totalNonZeroCounts,
    required this.data,
    required this.messages,
  });

  factory SrankBazaarStats.fromJson(Map<String, dynamic> json) {
    return SrankBazaarStats(
      status: json['status'] ?? '',
      date: json['date'] ?? '',
      totalNonZeroCounts: json['total_non_zero_counts'] ?? 0,
      data: StatsData.fromJson(json['data']),
      messages: List<String>.from(json['messages'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'date': date,
      'total_non_zero_counts': totalNonZeroCounts,
      'data': data.toJson(),
      'messages': messages,
    };
  }
}

class StatsData {
  final int totalSrankRegistrations;
  final int totalBusinesses;
  final int totalAdsets;
  final int totalJobs;
  final int totalJobseekers;

  StatsData({
    required this.totalSrankRegistrations,
    required this.totalBusinesses,
    required this.totalAdsets,
    required this.totalJobs,
    required this.totalJobseekers,
  });

  factory StatsData.fromJson(Map<String, dynamic> json) {
    return StatsData(
      totalSrankRegistrations: json['total_srank_registrations'] ?? 0,
      totalBusinesses: json['total_businesses'] ?? 0,
      totalAdsets: json['total_adsets'] ?? 0,
      totalJobs: json['total_jobs'] ?? 0,
      totalJobseekers: json['total_jobseekers'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_srank_registrations': totalSrankRegistrations,
      'total_businesses': totalBusinesses,
      'total_adsets': totalAdsets,
      'total_jobs': totalJobs,
      'total_jobseekers': totalJobseekers,
    };
  }
}
