import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:srankbazaar/CustomWidget/SrankButton.dart';
import 'package:srankbazaar/SrankBazaar.dart';

import '../../CustomWidget/PdfViewPage.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../Backend/Model/JobApplicationModel.dart';

class Jobhiringappliedstatus extends StatefulWidget {
  const Jobhiringappliedstatus({super.key});

  @override
  State<Jobhiringappliedstatus> createState() => _JobhiringappliedstatusState();
}

class _JobhiringappliedstatusState extends State<Jobhiringappliedstatus> {
  late final List<JobApplicationModel> jobApplications;
  final progress = Progressbar();
  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    jobApplications =
        (args['jobApplications'] as List<JobApplicationModel>?) ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('job_applications'.tr),
        backgroundColor: Colors.blueAccent,
      ),
      body: jobApplications.isEmpty
          ?  Center(child: Text("no_applications_found".tr))
          : ListView.builder(
              itemCount: jobApplications.length,
              itemBuilder: (context, index) {
                final item = jobApplications[index];
                final details = item.jobSeekerDetails;
                final String status =
                    item.status.toString(); // Pending / Shortlisted / Rejected

                return Card(
                  margin: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "👤 ${details.fullName}",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text("📧 Email: ${details.email}"),
                        Text("📱 Phone: ${details.phoneNo}"),
                        Text("💬 WhatsApp: ${details.whatsappNo}"),
                        Text("🧰 Experience: ${details.yearsExperience} Years"),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // ------------------------------------
                            // VIEW RESUME BUTTON
                            // ------------------------------------
                            if (details.resumeFile.isNotEmpty)
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PdfViewPage(
                                        Name: details.fullName,
                                        pdfUrl: details.resumeFile,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.picture_as_pdf),
                                label: Text("view_resume".tr),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                              ),

                            SizedBox(
                              width: 90,
                              child: SrankButtonAsync(
                                fontSize: 10,
                                text: status == "Shortlisted"
                                    ? "shortlisted".tr
                                    : "shortlist".tr,
                                onPressed: status == "Shortlisted"
                                    ? null // DISABLED IF ALREADY SHORTLISTED
                                    : () async {
                                        progress.show();
                                        final response = await SrankBazaar
                                            .shortlistCandidate(
                                          item.jobId.toString(),
                                          item.jobSeekerSrankId,
                                        );

                                        final responseData =
                                            json.decode(response!.body);

                                        if (response.statusCode == 200 &&
                                            responseData['status'] == true) {
                                          progress.hide();
                                          Get.snackbar(
                                              "shortlisted_successfully".tr,
                                              "candidate_added_to_shortlist".tr);
                                        } else {
                                          Get.snackbar("shortlist_failed".tr,
                                              "something_went_wrong".tr);
                                        }

                                        Navigator.of(context).pop();
                                      },
                                backColor: status == "Shortlisted"
                                    ? Colors.grey.shade400
                                    : Colors.teal,
                                textColor: Colors.white,
                                borderRadius: 8,
                              ),
                            ),

                            SizedBox(
                              width: 90,
                              child: SrankButtonAsync(
                                fontSize: 10,
                                text: status == "Rejected"
                                    ? "rejected".tr
                                    : "reject".tr,
                                onPressed: status == "Rejected"
                                    ? null // DISABLED IF ALREADY REJECTED
                                    : () async {
                                        progress.show();
                                        final response =
                                            await SrankBazaar.rejectCandidate(
                                          item.jobId.toString(),
                                          item.jobSeekerSrankId,
                                        );

                                        final responseData =
                                            json.decode(response!.body);

                                        if (response.statusCode == 200 &&
                                            responseData['status'] == true) {
                                          progress.hide();
                                          Get.snackbar("rejected_successfully".tr,
                                              "candidate_rejected".tr);
                                        } else {
                                          Get.snackbar("reject_failed".tr,
                                              "something_went_wrong".tr);
                                        }

                                        Navigator.of(context).pop();
                                      },
                                backColor: status == "Rejected"
                                    ? Colors.grey.shade400
                                    : Colors.red,
                                textColor: Colors.white,
                                borderRadius: 8,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
