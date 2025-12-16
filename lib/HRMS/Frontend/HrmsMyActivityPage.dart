// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../Constant/ConstantColor.dart';
import '../../../CustomWidget/SrankText.dart';
import '../../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Backend/JobCounterProvider.dart';
import '../Backend/JobMyActivityProvider.dart';
import '../Layout/AppbarLayout.dart';
import '../Layout/JobList.dart';
import '../Layout/JobStatuscard.dart';

class HrmsMyActivityPage extends StatelessWidget {
  const HrmsMyActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.backgroundBar,
      appBar: buildCustomAppBar(
        size: 160,
        context: context,
        message: SranKText(
          textlength: 60,
          TxtName: 'My Activity',
          TxtColor: CustomColor.backgroundBar,
        ),
        widget: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            buildJobStatusCard(
              count:
                  '${Provider.of<JobMyActivityProvider>(context).jobSeekerStatus.length}',
              label: 'Applied Jobs',
              iconColor: CustomColor.jobtopBars,
              textColor: Colors.blue.shade900,
              circleColor: Colors.blue.shade100,
            ),
            buildJobStatusCard(
              count:
                  '${Provider.of<JobMyActivityProvider>(context).savedJobs.length}',
              label: 'Saved Jobs',
              iconColor: Colors.orange,
              textColor: Colors.orange.shade900,
              circleColor: Colors.orange.shade100,
            ),
          ],
        ),
      ),
      body: SafeArea(child: JobSwipePage()),
    );
  }
}

class ShortListJob extends StatelessWidget {
  const ShortListJob({super.key});

  @override
  Widget build(BuildContext context) {
    final jobSeeker = Provider.of<JobMyActivityProvider>(context);
    final jobStatus = jobSeeker.shortlistedJobs;

    if (jobStatus.isEmpty) {
      return const Center(
        child: Text(
          "No shortlisted jobs",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );
    }

    return ListView.builder(
      itemCount: jobStatus.length,
      itemBuilder: (context, index) {
        final data = jobStatus[index];
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: JobCardWidget(
            like: false,
            jobTitle: data.jobTitle,
            companyName: data.companyName,
            salary: (data.monthlySalaryTo != null)
                ? '${data.monthlySalaryFrom}-${data.monthlySalaryTo} Per/M'
                : 'Not disclosed',
            location: '${data.district} | ${data.state}',
            experience:
                '${data.yearsOfExperience != 0 ? '${data.yearsOfExperience} years' : 'Fresher'}',
            vacancy: data.status,
            jobId: data.jobId.toString(),
          ),
        );
      },
    );
  }
}

class AppliedJobsTab extends StatelessWidget {
  const AppliedJobsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final jobSeeker = Provider.of<JobMyActivityProvider>(context);
    final jobStatus = jobSeeker.jobSeekerStatus;

    if (jobStatus.isEmpty) {
      return const Center(
        child: Text(
          "No applied jobs",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );
    }

    return ListView.builder(
      itemCount: jobStatus.length,
      itemBuilder: (context, index) {
        final data = jobStatus[index];
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: JobCardWidget(
            like: false,
            jobTitle: data.jobTitle,
            companyName: data.companyName,
            salary: (data.monthlySalaryTo != null)
                ? '${data.monthlySalaryFrom}-${data.monthlySalaryTo} /M'
                : 'Not disclosed',
            location: '${data.district} | ${data.state}',
            experience:
                '${data.yearsOfExperience != 0 ? '${data.yearsOfExperience} years' : 'Fresher'}',
            vacancy: data.status,
            jobId: data.jobId.toString(),
          ),
        );
      },
    );
  }
}

class SavedJobsTab extends StatelessWidget {
  const SavedJobsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final jobSeeker = Provider.of<JobMyActivityProvider>(context);
    final jobSpecific = Provider.of<UserProvider>(context);
    final jobSaved = jobSeeker.savedJobs;

    if (jobSaved.isEmpty) {
      return const Center(
        child: Text(
          "No saved jobs",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );
    }

    return ListView.builder(
      itemCount: jobSaved.length,
      itemBuilder: (context, index) {
        final data = jobSaved[index];
        final job = jobSpecific.fetchJobSpecific(data.jobId.toString());

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () {
              if (job != null) {
                Get.toNamed('/showJobDetails', arguments: {
                  "/job": job,
                });
              } else {
                print("🚫 Job not found for ID: ${data.jobId}");
              }
            },
            child: job != null
                ? JobCardWidget(
                    jobTitle: data.jobTitle,
                    companyName: data.jobCompany,
                    salary: data.jobSalary,
                    location: data.jobAddress,
                    experience: data.jobExperience,
                    vacancy: data.jobVacancy,
                    jobId: data.jobId.toString(),
                  )
                : JobCardWidget(
                    like: false,
                    color: Colors.grey.shade400,
                    jobTitle: data.jobTitle,
                    companyName: data.jobCompany,
                    salary: data.jobSalary,
                    location: data.jobAddress,
                    experience: data.jobExperience,
                    vacancy: data.jobVacancy,
                    jobId: data.jobId.toString(),
                  ),
          ),
        );
      },
    );
  }
}

// class ExpiredJobsTab extends StatelessWidget {
//   const ExpiredJobsTab({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.red.shade50,
//       child: const Center(
//         child: Text(
//           '0 jobs have expired',
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//         ),
//       ),
//     );
//   }
// }
