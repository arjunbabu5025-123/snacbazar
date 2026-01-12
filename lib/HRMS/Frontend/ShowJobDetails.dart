import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../CustomWidget/Modern.dart';
import '../../CustomHelperClass/CustomWidget.dart';
import '../../CustomWidget/BottomSheets.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Backend/JobMyActivityProvider.dart';
import '../Backend/Model/JobSeeker.dart';
import '../Backend/ToggelProvider.dart';

class Showjobdetails extends StatelessWidget {
  const Showjobdetails({super.key});

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<HrmsBottomNavBarProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    final Map arguments = Get.arguments ?? {};
    final JobModel job = arguments['/job'];
// ✅ If no job is passed, show fallback UI
    // ignore: unnecessary_null_comparison
    if (job == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("job_details".tr),
        ),
        body: Center(
          child: Text(
            "job_details_not_available".tr,
            style: TextStyle(fontSize: 16, color: Colors.red),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: CustomColor.jobbackgroundBar,
      appBar: AppBar(
        iconTheme: IconThemeData(color: CustomColor.jobbackgroundBar),
        backgroundColor: CustomColor.jobtopBars,
        title: Text(
          job.jobTitle.toString(),
          style: TextStyle(color: CustomColor.jobbackgroundBar),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Job Title & Company
            Text(job.jobTitle,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(job.companyName,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),

            const Divider(height: 32),

            /// Basic Job Info
            _buildInfoRow("location".tr, "${job.district}, ${job.state}"),
            _buildInfoRow("work_type".tr, job.workLocationType),
            _buildInfoRow("job_type".tr, job.jobType),
            _buildInfoRow("shift".tr, job.nightShift == "Yes" ? "night".tr : "day".tr),
            _buildInfoRow("working_time".tr, job.workingTime),
            _buildInfoRow("salary".tr,
                "${job.monthlySalaryFrom} - ${job.monthlySalaryTo} / month"),
            _buildInfoRow(
                "experience".tr,
                job.yearsOfExperience != 0
                    ? "${job.yearsOfExperience} years"
                    : "fresher".tr),
            _buildInfoRow("openings".tr, "${job.noOfOpening}"),

            const Divider(height: 32),

            /// Description
            Text("job_description".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(job.description),

            const Divider(height: 32),

            /// Requirements
            Text("requirements".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("qualification".tr, job.qualification),
            _buildInfoRow("gender".tr, job.gender),
            _buildInfoRow("language".tr,
                "${job.language}${job.otherLanguage.isNotEmpty ? " & ${job.otherLanguage}" : ""}"),
            _buildInfoRow("skills".tr, job.skills),

            const Divider(height: 32),

            /// Perks & Benefits
            Text("perks_and_benefits".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("incentive".tr, job.incentiveValue),
            _buildInfoRow("other_perks".tr, job.additionalPerks),
            _buildInfoRow("extra_info".tr, job.otherPerks),

            const Divider(height: 32),

            /// Application Details
            Text("application_info".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("posted_at".tr, DateFormat.yMMMd().format(job.postedAt)),
            _buildInfoRow("apply_before".tr,
                DateFormat.yMMMd().format(job.applicationDeadline)),
            _buildInfoRow("total_applications".tr, "${job.totalApplications}"),

            const Divider(height: 32),

            /// Contact Info
            Text("contact_company_info".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("contact_person".tr, job.contactPersonName),
            _buildInfoRow("phone".tr, job.phoneNumber.toString()),
            _buildInfoRow("email".tr, job.companyEmail),
            _buildInfoRow("whatsapp".tr, job.companyWhatsappNumber),
            _buildInfoRow("website".tr, job.companyWebsite),

            /// Social Media
            const SizedBox(height: 16),
            Text("social_media".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("facebook".tr, job.companyFacebook),
            _buildInfoRow("instagram".tr, job.companyInstagram),
            _buildInfoRow("linkedin".tr, job.companyLinkedin),
            _buildInfoRow("twitter".tr, job.companyTwitter),
            _buildInfoRow("youtube".tr, job.companyYoutube),
          ],
        ),
      ),

      /// Bottom Buttons
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: ModernButton(
                    onPressed: () async {
                      if(calculateProfileProgress(userProvider.jobSeekerProfile!)<0.70){
                        Future.delayed(Duration(seconds: 3), () {
                          showCustomSnackBar(
                            'oh_no'.tr,
                            "complete_profile_then_apply".tr,
                            color: Colors.red.shade700,
                          );
                          navProvider.setIndex(3);
                        });
                      }
                      try {
                        final response = await SrankBazaar.jobApply(
                            user!.srankId.toString(), job.jobId.toString());
                        final responseData = json.decode(response!.body);
                        print(response.body);
                        if (responseData['status'] == true) {
                          await context
                              .read<JobMyActivityProvider>()
                              .fetchJobStatus();

                          // ✅ Success Dialog
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text('congratulations'.tr),
                                content: Text(
                                  'job_application_success_message'.tr,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: Text('ok'.tr),
                                  ),
                                ],
                              ),
                            );
                          }
                        } else {
                          Navigator.pop(context); // pehle pop karo
                          Future.delayed(Duration(milliseconds: 300), () {
                            showCustomSnackBar(
                              'oh_no'.tr,
                              responseData['message'],
                              color: Colors.red.shade700,
                            );
                            navProvider.setIndex(3);
                          });
                        }
                      } catch (e) {}
                    },
                    text: "apply_now".tr),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ModernButton(
                  color: Colors.green,
                  onPressed: () async {
                    onSheetShowContents(context,Material(
                      color: Colors.transparent,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            /// Drag Handle
                            Container(
                              width: 50,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Text(
                              "contact_seller".tr,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),

                            const SizedBox(height: 20),

                            /// Buttons
                            Row(
                              children: [

                                /// Call
                                Expanded(
                                  child: _contactButton(
                                    icon: Icons.call,
                                    label: "call".tr,
                                    color: Colors.blue,
                                    onTap:()=>UrlHelper.call(context, job.phoneNumber.toString()),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                /// WhatsApp
                                Expanded(
                                  child: _contactButton(
                                    icon: Iconsax.message,
                                    label: "whatsapp".tr,
                                    color: const Color(0xff25D366),
                                    onTap: ()=>UrlHelper.whatsapp(context, job.phoneNumber.toString()),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ));
                  },
                  text: 'contact'.tr,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Widget to create a clean info row
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 3,
              child: Text("$title:",
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 5, child: Text(value.isNotEmpty ? value : 'N/A')),
        ],
      ),
    );
  }

  Widget _contactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: color.withOpacity(.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }
}



