import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';

import '../../../CustomWidget/SrankText.dart';
import '../../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Layout/AppbarLayout.dart';
import '../Layout/JobList.dart';

class HrmsAllJobsPage extends StatelessWidget {
  const HrmsAllJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final jobSeeker = Provider.of<UserProvider>(context);
    final job = jobSeeker.jobSeeker;
    if (job.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("all_jobs".tr)),
        body: Center(child: Text("no_jobs".tr)),
      );
    }
    return Scaffold(
      backgroundColor: CustomColor.backgroundBar,
      appBar: buildCustomAppBar(
        context: context,
        message: SranKText(
          TxtName: 'all_jobs'.tr,
          TxtColor: CustomColor.backgroundBar,
        ),
        widget: search(context),
      ),
      body: ListView.builder(
        itemCount: job.length, // Print 10 JobCardWidgets
        itemBuilder: (context, index) {
          final data = job[index];
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () {
                Get.toNamed('/showJobDetails', arguments: {
                  "/job": data,
                });
              },
              child: JobCardWidget(
                jobTitle: data.jobTitle,
                companyName: data.companyName,
                // ignore: unnecessary_null_comparison
                salary: (data.monthlySalaryTo != null)
                    ? '${data.monthlySalaryFrom}-${data.monthlySalaryTo} /M'
                    : 'not_disclosed'.tr,
                location: '${data.district} | ${data.state}',
                experience:
                    data.yearsOfExperience != 0 ? '${data.yearsOfExperience} years' : 'Fresher',
                vacancy: '${data.noOfOpening} vacancy',
                jobId: data.jobId.toString(),
              ),
            ),
          );
        },
      ),
    );
  }
}
