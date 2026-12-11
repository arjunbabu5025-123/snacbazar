import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';

import '../../../CustomWidget/SrankText.dart';
import '../../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Layout/PdfViewer.dart';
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

                salary: (data.monthlySalaryTo != null)
                    ? '${data.monthlySalaryFrom}-${data.monthlySalaryTo} ${'per_month'.tr}'
                    : 'not_disclosed'.tr,

                location: '${data.district} | ${data.state}',

                experience: data.yearsOfExperience != 0
                    ? 'years_experience'.trParams({
                  'year': data.yearsOfExperience.toString(),
                })
                    : 'fresher'.tr,

                jobId: data.jobId.toString(),

                vacancy: data.noOfOpening == 1
                    ? 'vacancy'.trParams({
                  'count': data.noOfOpening.toString(),
                })
                    : 'vacancy_plural'.trParams({
                  'count': data.noOfOpening.toString(),
                }),
              ),
            ),
          );
        },
      ),
    );
  }
}
