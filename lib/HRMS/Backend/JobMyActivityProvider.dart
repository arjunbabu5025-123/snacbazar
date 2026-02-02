import 'dart:convert';
import 'package:api_caller/api_caller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:srankbazaar/bittudev.dart';
import '../../Database/DBHelper.dart';
import 'Model/JobStatusModel.dart';
import 'Model/SavedJobModel.dart';

class JobMyActivityProvider with ChangeNotifier {
  List<JobApplicationModel> _jobSeekerStatus = [];

  List<JobApplicationModel> get jobSeekerStatus => _jobSeekerStatus;

  Future<void> fetchJobStatus() async {
    try {
      final response = await ApiHelperBase.post(
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        'https://srankbazaar.com/API/candidatejobapplystatus.php',
        body: jsonEncode({"srank_id": UserRepository.getSUID()}),
      );

      if (response != null && response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          _jobSeekerStatus = decoded
              .map((item) => JobApplicationModel.fromJson(item))
              .toList();
        } else {
          debugPrint(
              "error_unexpected_json_format ${decoded.runtimeType}".tr);
          _jobSeekerStatus = [];
        }
      } else {
        debugPrint("error_failed_load_job_status: HTTP ${response?.statusCode}".tr,);
        _jobSeekerStatus = [];
      }
    } catch (e, stackTrace) {
      debugPrint("error_fetching_job_status: $e\n$stackTrace".tr);
      _jobSeekerStatus = [];
    }

    notifyListeners();
  }

  List<JobApplicationModel> get appliedJobs => _jobSeekerStatus
      .where((job) => job.status.toLowerCase() == 'pending')
      .toList();

  List<JobApplicationModel> get rejectedJobs => _jobSeekerStatus
      .where((job) => job.status.toLowerCase() == 'rejected')
      .toList();

  List<JobApplicationModel> get shortlistedJobs => _jobSeekerStatus
      .where((job) => job.status.toLowerCase() == 'shortlisted')
      .toList();

// Job counts
  int get appliedCount => appliedJobs.length;
  int get rejectedCount => rejectedJobs.length;
  int get shortlistedCount => shortlistedJobs.length;

  final List<SaveJobModel> _savedJobs = [];
  List<SaveJobModel> get savedJobs => _savedJobs;
  final List<SaveJobModel> _expireJobs = [];
  List<SaveJobModel> get expireJobs => _expireJobs;

  bool isJobSaved(String jobId) {
    return _savedJobs.any((job) => job.jobId == jobId);
  }

  Future<void> loadSavedJobs() async {
    final db = DBHelper.getInstance;
    final jobs = await db.jobSavedList();
    _savedJobs.clear();
    _savedJobs.addAll(jobs);
    notifyListeners();
  }

  void toggleSaveJob(SaveJobModel job) async {
    final db = DBHelper.getInstance;
    final index = _savedJobs.indexWhere((j) => j.jobId == job.jobId);

    if (index != -1) {
      _savedJobs.removeAt(index);
      await db.deleteJobById(job.jobId);
    } else {
      _savedJobs.add(job);
      await db.addJobSaved(job);
    }
    notifyListeners();
  }
}
