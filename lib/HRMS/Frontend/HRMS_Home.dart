import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/CustomWidget/ProgressBarCustom.dart';
import 'package:srankbazaar/bittudev.dart';
import '../../../Constant/ConstantColor.dart';
import '../../../CustomWidget/SrankText.dart';
import '../Backend/ToggelProvider.dart';
import '../Layout/PdfViewer.dart';
import '../Layout/JobList.dart';
import '../Layout/JobVcard.dart';
import '../Layout/QuickSearch.dart';

class HrmsHomePage extends StatelessWidget {
  const HrmsHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<HrmsBottomNavBarProvider>(context);
    final jobSeeker = Provider.of<UserProvider>(context);
    final jobSeekerLatest = jobSeeker.jobSeekerLatest;

    final filteredJobs =
        jobSeekerLatest.length > 2 ? List.from(jobSeekerLatest.sublist(2)) : [];

    filteredJobs.shuffle();
    final selectedJobs = filteredJobs.take(4).toList();

    return Scaffold(
      backgroundColor: CustomColor.backgroundBar,
      appBar: buildCustomAppBar(
        context: context,
        message: Expanded(
          child: GestureDetector(
            onTap: () => Get.toNamed('/location'),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SranKText(
                      TxtName: 'location'.tr,
                      Txtfontweight: FontWeight.bold,
                      Txtsize: 18,
                      TxtColor: CustomColor.backgroundBar,
                      textlength: 40,
                    ),
                    const SizedBox(height: 4),
                    Consumer<AddressProvider>(
                      builder: (context, home, child) {
                        return SranKText(
                          TxtName: home.placemark != null
                              ? "${home.placemark!.subLocality}, ${home.placemark!.locality}"
                              : "please_wait".tr,
                          Txtfontweight: FontWeight.w500,
                          Txtsize: 13,
                          TxtColor: CustomColor.backgroundBar,
                          textlength: 40,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        widget: search(context),
      ),
      body: jobSeeker.jobSeekerProgress
          ? Center(child: PlatformProgress())
          : jobSeekerLatest.isEmpty
              ? Center(child:ProfileRequiredPage())
              : Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SranKText(TxtName: 'quick_search'.tr),
                          jobFeatureCardRow(),
                          SranKText(TxtName: 'latest_job'.tr),
                          if (jobSeekerLatest.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: JobCard(
                                    onClick: () {
                                      Get.toNamed('/showJobDetails',
                                          arguments: {
                                            "/job": jobSeekerLatest[0],
                                          });
                                    },
                                    title: jobSeekerLatest[0].jobTitle,
                                    company: jobSeekerLatest[0].companyName,
                                    location: jobSeekerLatest[0].state,
                                    salary:
                                        '${jobSeekerLatest[0].monthlySalaryFrom}-${jobSeekerLatest[0].monthlySalaryTo}/month',
                                    type: jobSeekerLatest[0].jobType,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (jobSeekerLatest.length >= 2)
                                  Flexible(
                                    child: JobCard(
                                      onClick: () {
                                        Get.toNamed('/showJobDetails',
                                            arguments: {
                                              "/job": jobSeekerLatest[1],
                                            });
                                      },
                                      title: jobSeekerLatest[1].jobTitle,
                                      company: jobSeekerLatest[1].companyName,
                                      location: jobSeekerLatest[1].state,
                                      salary:
                                          '${jobSeekerLatest[1].monthlySalaryFrom}-${jobSeekerLatest[1].monthlySalaryTo}/month',
                                      type: jobSeekerLatest[1].jobType,
                                    ),
                                  ),
                              ],
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: SranKText(
                                TxtName: 'more_jobs_soon'.tr,
                                Txtfontweight: FontWeight.w400,
                                Txtsize: 14,
                              ),
                            ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SranKText(
                                      TxtName: 'apply_to_jobs'.tr,
                                      Txtsize: 16),
                                  SranKText(
                                    TxtName:
                                        'top_5_matching_jobs'.tr,
                                    Txtfontweight: FontWeight.w200,
                                    Txtsize: 13,
                                    textlength: 100,
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => navProvider.setIndex(1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: CustomColor.jobtopBars,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: SranKText(
                                      TxtName: 'viewAll'.tr, Txtsize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...List.generate(selectedJobs.length, (index) {
                            final job = selectedJobs[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: GestureDetector(
                                onTap: () {
                                  Get.toNamed('/showJobDetails', arguments: {
                                    "/job": job,
                                  });
                                },
                                child: JobCardWidget(
                                  jobTitle: job.jobTitle ?? 'N/A',
                                  companyName: job.companyName ?? 'N/A',

                                  salary:
                                  '${job.monthlySalaryFrom}-${job.monthlySalaryTo} ${'per_month'.tr}',

                                  location: job.state ?? 'unknown',

                                  experience: job.yearsOfExperience != 0
                                      ? 'years_experience'.trParams({
                                    'year': job.yearsOfExperience.toString(),
                                  })
                                      : 'fresher'.tr,

                                  vacancy: job.noOfOpening == 1
                                      ? 'vacancy'.trParams({
                                    'count': job.noOfOpening.toString(),
                                  })
                                      : 'vacancy_plural'.trParams({
                                    'count': job.noOfOpening.toString(),
                                  }),

                                  jobId: job.jobId.toString(),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
class ProfileRequiredPage extends StatelessWidget {
  const ProfileRequiredPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon / Illustration
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color:CustomColor.jobtopBars.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 60,
                  color: CustomColor.jobtopBars,
                ),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                'create_your_profile'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              Text(
                'complete_profile_required'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 32),

              // CTA Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CustomColor.jobtopBars,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Provider.of<HrmsBottomNavBarProvider>(context,listen: false).setIndex(3);
                  },
                  child: Text(
                    'create_profile'.tr,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Secondary action
              TextButton(
                onPressed: () {
                  Get.back();
                },
                child: Text(
                  'maybe_Later'.tr,
                  style: TextStyle(color: Colors.black45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
