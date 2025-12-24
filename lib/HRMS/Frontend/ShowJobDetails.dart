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
          title: const Text("Job Details"),
        ),
        body: const Center(
          child: Text(
            "⚠️ Job details not available",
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
            _buildInfoRow("Location", "${job.district}, ${job.state}"),
            _buildInfoRow("Work Type", job.workLocationType),
            _buildInfoRow("Job Type", job.jobType),
            _buildInfoRow("Shift", job.nightShift == "Yes" ? "Night" : "Day"),
            _buildInfoRow("Working Time", job.workingTime),
            _buildInfoRow("Salary",
                "${job.monthlySalaryFrom} - ${job.monthlySalaryTo} / month"),
            _buildInfoRow(
                "Experience",
                job.yearsOfExperience != 0
                    ? "${job.yearsOfExperience} years"
                    : "Fresher"),
            _buildInfoRow("Openings", "${job.noOfOpening}"),

            const Divider(height: 32),

            /// Description
            const Text("Job Description",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(job.description),

            const Divider(height: 32),

            /// Requirements
            const Text("Requirements",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("Qualification", job.qualification),
            _buildInfoRow("Gender", job.gender),
            _buildInfoRow("Language",
                "${job.language}${job.otherLanguage.isNotEmpty ? " & ${job.otherLanguage}" : ""}"),
            _buildInfoRow("Skills", job.skills),

            const Divider(height: 32),

            /// Perks & Benefits
            const Text("Perks & Benefits",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("Incentive", job.incentiveValue),
            _buildInfoRow("Other Perks", job.additionalPerks),
            _buildInfoRow("Extra Info", job.otherPerks),

            const Divider(height: 32),

            /// Application Details
            const Text("Application Info",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("Posted At", DateFormat.yMMMd().format(job.postedAt)),
            _buildInfoRow("Apply Before",
                DateFormat.yMMMd().format(job.applicationDeadline)),
            _buildInfoRow("Total Applications", "${job.totalApplications}"),

            const Divider(height: 32),

            /// Contact Info
            const Text("Contact & Company Info",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("Contact Person", job.contactPersonName),
            _buildInfoRow("Phone", job.phoneNumber.toString()),
            _buildInfoRow("Email", job.companyEmail),
            _buildInfoRow("WhatsApp", job.companyWhatsappNumber),
            _buildInfoRow("Website", job.companyWebsite),

            /// Social Media
            const SizedBox(height: 16),
            const Text("Social Media",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildInfoRow("Facebook", job.companyFacebook),
            _buildInfoRow("Instagram", job.companyInstagram),
            _buildInfoRow("LinkedIn", job.companyLinkedin),
            _buildInfoRow("Twitter", job.companyTwitter),
            _buildInfoRow("YouTube", job.companyYoutube),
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
                            'Ohh No!',
                            "Please Complete Your Profile Then Apply",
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
                          // ✅ Provider से data fetch
                          await context
                              .read<JobMyActivityProvider>()
                              .fetchJobStatus();

                          // ✅ Success Dialog
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('🎉 Congratulations!'),
                                content: const Text(
                                  'Your job application was submitted successfully.\n\nBest of Luck! 👍',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          }
                        } else {
                          Navigator.pop(context); // pehle pop karo
                          Future.delayed(Duration(milliseconds: 300), () {
                            showCustomSnackBar(
                              'Ohh No!',
                              responseData['message'],
                              color: Colors.red.shade700,
                            );
                            navProvider.setIndex(3);
                          });
                        }
                      } catch (e) {}
                    },
                    text: "Apply Now"),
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

                            const Text(
                              "Contact Seller",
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
                                    label: "Call",
                                    color: Colors.blue,
                                    onTap:()=>UrlHelper.call(context, job.phoneNumber.toString()),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                /// WhatsApp
                                Expanded(
                                  child: _contactButton(
                                    icon: Iconsax.message,
                                    label: "WhatsApp",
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
                  text: 'Contact',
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



