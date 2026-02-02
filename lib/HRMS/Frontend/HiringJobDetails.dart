import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Backend/Model/JobHiringModel.dart';

class JobDetailPage extends StatelessWidget {
  const JobDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final JobModelHire job = arguments['/data'];

    Widget buildInfoRow(IconData icon, String title, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withOpacity(0.1),
              ),
              padding: EdgeInsets.all(10),
              child: Icon(icon, color: Colors.blueAccent, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 16,
                    height: 1.3,
                  ),
                  children: [
                    TextSpan(
                      text: "$title: ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                        fontSize: 17,
                      ),
                    ),
                    TextSpan(
                      text: value.isNotEmpty ? value : "N/A",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget sectionHeader(String text) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 24),
          Text(
            text,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 4),
            height: 3,
            width: 90,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blueAccent, Colors.lightBlueAccent],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 16),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.lightBlueAccent],
            ),
          ),
        ),
        title: Text('job_details'.tr),
        centerTitle: true,
        elevation: 6,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.jobTitle,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                  shadows: [
                    Shadow(
                      blurRadius: 5,
                      color: Colors.blueAccent.withOpacity(0.3),
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 6),
              Text(
                job.companyName,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              Divider(
                height: 32,
                thickness: 2,
                color: Colors.blueAccent.withOpacity(0.4),
              ),
              sectionHeader("basic_information".tr),
              buildInfoRow(Icons.category, "category".tr, job.jobCategory),
              buildInfoRow(Icons.location_on, "location".tr, job.location),
              buildInfoRow(Icons.access_time, "working_time".tr, job.workingTime),
              buildInfoRow(Icons.schedule, "job_type".tr, job.jobType),
              buildInfoRow(Icons.monetization_on, "salary_range".tr,
                  "${job.monthlySalaryFrom} - ${job.monthlySalaryTo}"),
              buildInfoRow(Icons.people, "experience".tr,
                  "${job.totalExperience} (${job.yearsOfExperience} years)"),
              buildInfoRow(Icons.language, "languages".tr, job.language),
              buildInfoRow(Icons.perm_contact_calendar, "contact_person".tr,
                  job.contactPersonName),
              buildInfoRow(
                  Icons.phone, "phone_number".tr, job.phoneNumber.toString()),
              sectionHeader("job_description".tr),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  job.description.isNotEmpty
                      ? job.description
                      : "no_description_provided".tr,
                  style: TextStyle(
                      fontSize: 16, height: 1.4, color: Colors.grey[800]),
                ),
              ),
              sectionHeader("additional_details".tr),
              buildInfoRow(
                  Icons.nightlight_round, "night_shift".tr, job.nightShift),
              buildInfoRow(Icons.wb_sunny, "day_shift".tr, job.dayShift),
              buildInfoRow(
                  Icons.work, "work_location_type".tr, job.workLocationType),
              buildInfoRow(Icons.payment, "payment_type".tr, job.paymentType),
              buildInfoRow(
                  Icons.card_giftcard,
                  "additional_perks".tr,
                  job.additionalPerks.isNotEmpty
                      ? job.additionalPerks
                      : "none".tr),
              buildInfoRow(Icons.date_range, "application_deadline".tr,
                  job.applicationDeadline),
              buildInfoRow(Icons.email, "company_email".tr, job.companyEmail),
              buildInfoRow(Icons.web, "website".tr, job.companyWebsite),
            ],
          ),
        ),
      ),
    );
  }
}
