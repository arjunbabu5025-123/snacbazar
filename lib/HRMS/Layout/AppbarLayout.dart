import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:iconsax/iconsax.dart';

import '../../../Constant/ConstantColor.dart';
import '../../../Constant/ConstantString.dart';
import '../../../CustomFunction.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
// ignore: duplicate_import
import 'package:flutter/material.dart';

import '../Backend/Model/JobSeekerProfile.dart';

PreferredSize buildCustomAppBar({
  required BuildContext context,
  required Widget message,
  required Widget widget,
  double size = 110,
  // VoidCallback? onSearchTap,
  // Color backgroundColor = Colors.green,
}) {
  return PreferredSize(
    preferredSize: Size.fromHeight(size), // 👈 Increase height as needed
    child: AppBar(
      backgroundColor: CustomColor.jobtopBars,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                children: [
                  GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Icon(Icons.arrow_back_ios_new_outlined,
                          color: CustomColor.backgroundBar, size: 30)),
                  const SizedBox(width: 8),
                  message,
                ],
              ),
              widget
            ],
          ),
        ),
      ),
    ),
  );
}

Widget search(BuildContext context) {
  return GestureDetector(
    onTap: () => Get.toNamed('/hrmsSearch'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(top: 6), // spacing from address
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          )
        ],
        border: Border.all(color: Colors.green.withOpacity(0.4), width: 0.6),
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.search_normal_14,
            color: CustomColor.jobtopBars,
            size: 20,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 190, // Adjust as needed
            height: 20,
            child:
                bannerTextShow(context, hrmsSearchData, CustomColor.jobtopBars),
          ),
        ],
      ),
    ),
  );
}

Future<void> buildResumePdfPreview(
    BuildContext context, JobSeekerProfile profile) async {
  final pdf = pw.Document();
  final netImage = await networkImage(profile.profilePicture!);
  pdf.addPage(
    pw.Page(
      build: (pw.Context context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment:
                pw.CrossAxisAlignment.center, // center align with image
            children: [
              // Profile Image
              pw.ClipOval(
                child: pw.Image(
                  netImage,
                  width: 100,
                  height: 100,
                  fit: pw.BoxFit.cover,
                ),
              ),
              pw.SizedBox(width: 50), // spacing between image and text

              // Name & Email Section (center aligned)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    profile.fullName?.toUpperCase() ?? "NO NAME",
                    style: pw.TextStyle(
                      fontSize: 40,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    '${profile.preferredDistrict ?? "N/A"} | ${profile.preferredState ?? "N/A"}',
                    style: pw.TextStyle(fontSize: 20),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          if (profile.whatsappNo != null)
            pw.Text("WhatsApp: ${profile.whatsappNo}"),
          pw.Divider(),
          pw.Text("Profile Summary",
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Text("Gender: ${profile.gender ?? "-"}"),
          pw.Text("DOB: ${profile.dob ?? "-"}"),
          pw.Text("Education: ${profile.education ?? "-"}"),
          pw.Text("Experience: ${profile.experience ?? "-"}"),
          pw.Text("Skills: ${profile.candidateSkills ?? "-"}"),
          pw.SizedBox(height: 12),
          pw.Text("Work Experience",
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Text("Company: ${profile.companyName ?? "-"}"),
          pw.Text("Job Title: ${profile.jobTitle ?? "-"}"),
          pw.Text("Salary: ${profile.monthlySalary?.toString() ?? "-"}"),
          pw.Text("Currently Working: ${profile.currentlyWorking ?? "-"}"),
          pw.SizedBox(height: 12),
          pw.Text("Preferred Locations",
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Text("State: ${profile.preferredState ?? "-"}"),
          pw.Text("District: ${profile.preferredDistrict ?? "-"}"),
          pw.Text("City: ${profile.preferredCity ?? "-"}"),
          if (profile.preferredLocation != null)
            pw.Text("Other: ${profile.preferredLocation!.join(", ")}"),
        ],
      ),
    ),
  );

  /// Navigate to Preview Screen
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text("Resume Preview"),
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: () async {
                // Save/Print when button clicked
                await Printing.layoutPdf(
                  onLayout: (format) async => pdf.save(),
                );
              },
            ),
          ],
        ),
        body: PdfPreview(
          build: (format) async => pdf.save(),
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          allowSharing: false, // disable auto-share option
          allowPrinting: false, // disable auto-print option
        ),
      ),
    ),
  );
}
