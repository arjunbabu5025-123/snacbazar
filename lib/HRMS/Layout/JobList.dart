import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../Constant/ConstantColor.dart';
import '../../../CustomWidget/SrankIconsButton.dart';
import '../../../CustomWidget/SrankText.dart';
import '../../CustomWidget/CustomDivider.dart';
import '../Backend/JobMyActivityProvider.dart';
import '../Backend/Model/SavedJobModel.dart';
import 'CustomLayout.dart';

class JobCardWidget extends StatelessWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String salary;
  final String location;
  final String experience;
  final String vacancy;
  final bool like;
  final Color color;
  final VoidCallback? experienceClick;
  final VoidCallback? vacencyClick;

  const JobCardWidget({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.salary,
    required this.location,
    required this.experience,
    required this.vacancy,
    this.like = true,
    this.color = Colors.white,
    this.experienceClick,
    this.vacencyClick,
  });

  @override
  Widget build(BuildContext context) {
    final isSaved = context.watch<JobMyActivityProvider>().isJobSaved(jobId);

    return Card(
      margin: EdgeInsets.zero,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          children: [
            /// Top Row with title and company
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SrankIcon(
                      icon: FontAwesomeIcons.building.data,
                      color: Colors.black,
                      iconSize: 30,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SranKText(
                          TxtName: jobTitle,
                          Txtsize: 18,
                          TxtColor: CustomColor.jobtopBars,
                          textlength: 30,
                        ),
                        SranKText(
                          TxtName: companyName,
                          Txtsize: 12,
                          Txtfontweight: FontWeight.w500,
                          textlength: 50,
                        ),
                      ],
                    ),
                  ],
                ),
                Icon(
                  Iconsax.arrow_circle_right,
                  size: 25,
                  color: CustomColor.jobtopBars,
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// Salary & Location
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FontAwesomeIcons.moneyCheckDollar.data,
                            size: 17,
                            color: Colors.green.shade700,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              salary,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            FontAwesomeIcons.locationArrow.data,
                            size: 17,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              location,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                like
                    ? GestureDetector(
                        onTap: () {
                          final jobModel = SaveJobModel(
                            jobId: jobId,
                            jobTitle: jobTitle,
                            jobCompany: companyName,
                            jobSalary: salary,
                            jobAddress: location,
                            jobExperience: experience,
                            jobVacancy: vacancy,
                            jobCreatedAt: DateTime.now().toIso8601String(),
                          );
                          context
                              .read<JobMyActivityProvider>()
                              .toggleSaveJob(jobModel);
                        },
                        child: Icon(
                          isSaved
                              ? FontAwesomeIcons.solidHeart.data
                              : FontAwesomeIcons.heart.data,
                          size: 25,
                          color: isSaved ? Colors.red : CustomColor.jobtopBars,
                        ),
                      )
                    : Container(),
              ],
            ),

            const SizedBox(height: 10),
            const CustomDivider(),

            /// Tags
            Row(
              children: [
                GestureDetector(
                  onTap: experienceClick, // ✅ optional
                  child: ModerContainer(
                    child: Text(
                      experience,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    color: Colors.green.shade100,
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: vacencyClick, // ✅ optional
                  child: ModerContainer(
                    child: Text(
                      vacancy,
                      style: TextStyle(
                        color: Colors.blue.shade800,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    color: Colors.blue.shade50,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
