import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/HRMS/Layout/CustomLayout.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import 'package:srankbazaar/bittudev.dart';
import '../Constant/ConstantColor.dart';
import '../CustomWidget/SrankText.dart';
import 'Backend/JobHiringAddProfile.dart';
import 'Backend/Model/JobApplicationModel.dart';
import 'Backend/Model/JobHiringModel.dart';
import 'Frontend/JobHiringCondition.dart';
import 'Layout/AppbarLayout.dart';
import 'Layout/JobList.dart';

class Jobhiring extends StatefulWidget {
  const Jobhiring({super.key});

  @override
  State<Jobhiring> createState() => _JobhiringState();
}

class _JobhiringState extends State<Jobhiring> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await context.read<JobProfileProvider>().fetchJobCategories();
        await context.read<JobProfileProvider>().fetchJobHire();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final jobHiringProvider =
        Provider.of<JobProfileProvider?>(context, listen: true);
    final profileProvider = jobHiringProvider?.jobModelHire;

    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: buildCustomAppBar(
        size: 110,
        context: context,
        message: SranKText(
          textlength: 60,
          TxtName: 'Hiring Dashboard',
          TxtColor: CustomColor.backgroundBar,
          Txtsize: 18,
          Txtfontweight: FontWeight.bold,
        ),
        widget: ModerContainer(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SranKText(
              TxtName: 'Easily post, manage, and track Local Candidate.',
              Txtsize: 13,
              textlength: 100,
              TxtColor: Colors.grey[700]!,
            ),
          ),
        ),
      ),
      body: profileProvider != null
          ? SingleChildScrollView(
              child: Column(
                children: [
                  ...profileProvider.asMap().entries.map((entry) {
                    final job = entry.value;
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                        onTap: () async {
                          final List<JobApplicationModel> applications =
                              await SrankBazaar.jobHiringJobApplied(
                            srank_id: UserRepository.getSUID()!,
                            jobId: job.jobId,
                          );
                          if (applications.isNotEmpty) {
                            Get.toNamed('/jobhiringappliedstatus', arguments: {
                              'jobApplications': applications,
                            });
                          } else {
                            Get.snackbar("No Applications",
                                "No applicants found for this job.");
                          }
                        },
                        child: JobCardWidget(
                          jobId: '${job.jobId}',
                          jobTitle: '${job.jobTitle}',
                          companyName: job.companyName,
                          salary:
                              '${job.monthlySalaryFrom} - ${job.monthlySalaryTo}',
                          location: job.fullAddress,
                          experience: 'Edit',
                          vacancy: "View",
                          like: false,
                          experienceClick: () => _editPost(job),
                          vacencyClick: () => _view(job),
                        ),
                      ),
                    );
                  }).toList(),
                  if (profileProvider.length == 0)
                    SizedBox(
                        height: 330,
                        child: Lottie.asset(
                            'assets/lottie/Animation - 1748340266077.json')),
                  const SupportPolicyCard(),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  Lottie.asset('assets/lottie/Animation - 1748340266077.json'),
                  const SupportPolicyCard(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/jobhiringadd', arguments: {
          '/title': 'Create Job',
        }),
        icon: const Icon(FontAwesomeIcons.add, color: Colors.white),
        label: const Text("Create Job",
            style: TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: const Color(0xFF0052CC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }

  void _view(JobModelHire jobHire) {
    Get.toNamed('/jobHiringDetails', arguments: {"/data": jobHire});
  }

  void _editPost(JobModelHire jobHire) {
    Get.toNamed('/jobhiringadd', arguments: {
      '/data': jobHire,
      '/title': 'Update Job',
    });
  }
}
