import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:lottie/lottie.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:youtube_details/youtube_details.dart';
import 'package:youtube_details/src/Model/channel_details_model.dart';
import '../Comptech.dart';
import '../Constant/AppFonts.dart';
import '../CustomWidget/BottomSheets.dart';
import '../HRMS/Backend/Model/JobSeekerProfile.dart';
import '../HRMS/Layout/CustomLayout.dart';

GestureDetector goToSite(BuildContext context) {
  return GestureDetector(
    onTap: () => UrlHelper.openUrl(
        context, 'https://www.srankbazaar.com'), // Open the link on tap
    child: RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(
          color: Colors.black, // Default text color
          fontSize: 12.5, // Adjust font size as needed
          fontWeight: FontWeight.bold,
        ),
        children: <TextSpan>[
          TextSpan(
            text: 'www.srankbazaar.com',
            style: TextStyle(
              fontSize: 14,
              color: CustomColor.primaryColor,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                UrlHelper.openUrl(context,
                    'https://www.srankbazaar.com'); // corrected link & lazy call
              },
          ),
        ],
      ),
    ),
  );
}

Widget promoCodeHeader({
  required VoidCallback onViewAll,
}) {
  return Material(
    color: Colors.transparent,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SranKText(
          TxtName: 'apply_offer_coupon'.tr,
          Txtsize: 14,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white, // no background
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.green.shade800, width: 1.3),
          ),
          child: Row(
            children: [
              Text(
                "enter_promo_code".tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onViewAll,
                child: Row(
                  children: [
                    Text(
                      "apply".tr,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors
                            .green.shade800, // light blue for premium look
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void printCleanJson(Map<String, dynamic> jsonData) {
  const encoder = JsonEncoder.withIndent('  ');
  final pretty = encoder.convert(jsonData);

  for (var line in pretty.split('\n')) {
    debugPrint(line); // This prints without flutter:
  }
}

bool showYoutubeChannel(String categoryId) {
  List<String> data = ['62', '174', '602'];
  List<String> idList =
      categoryId.split(','); // "62,174,378" → ['62','174','378']
  return false;
  return idList.any((id) => data.contains(id));
}

Widget addBusinessInform(
    {required BuildContext context,
    required String heading,
    required String about,
    required String image,
    bool buttonShow = true}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        heading.tr,
        textAlign: TextAlign.center,
        style: AppFonts.roboto(size: 28).copyWith(
          fontWeight: FontWeight.bold,
          color: buttonShow ? Colors.green.shade500 : Colors.red,
        ),
      ),
      Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              about.tr,
              style: AppFonts.firaSans(size: 16).copyWith(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 1,
            child: AspectRatio(
              aspectRatio: 1,
              child: Lottie.asset(
                image,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      SizedBox(
        height: 10,
      ),
      if (buttonShow)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SrankButton(
              width: 100,
              text: 'no'.tr,
              onPressed: () {
                Navigator.of(context).pop();
                onSheetShowContents(
                    context,
                    addBusinessInform(
                        context: context,
                        buttonShow: false,
                        heading: 'ohh_sorry'.tr,
                        about: 'move_to_business_location'.tr,
                        image: 'assets/lottie/WalkOnStores.json'));
              },
              backColor: Colors.red,
            ),
            SrankButton(
              width: 150,
              text: 'yes'.tr,
              onPressed: () {
                Navigator.of(context).pop();
                Get.toNamed(Routes.addBusinessDetails);
              },
            )
          ],
        ),
      if (!buttonShow)
        SrankButton(
          width: 200,
          text: 'okay'.tr,
          onPressed: () {
            Navigator.of(context).pop();
          },
        )
    ],
  );
}

Widget channelDetailsCard(
  ChannelDetailsModel model,
  String btnText,
  String channelId,
  void Function(String, ChannelDetailsModel) onTap,
) {
  return Row(
    children: [
      // Profile Image
      ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Image.network(
          model.profileImage ?? "",
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Icon(Icons.person, size: 26, color: Colors.white),
          ),
        ),
      ),

      const SizedBox(width: 12),

      // Title + Meta
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              model.title ?? "no_name".tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              model.meta ?? "",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),

      // Button
      ModerContainer(
        color: Colors.blueAccent.withOpacity(0.3),
        onTap: () => onTap(channelId, model),
        child: Text(
          btnText,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

Widget buildServiceHeader({
  required VoidCallback onTap,
  String title = 'Services',
  String subtitle = 'Add services you offer',
  String buttonText = 'Add',
  Color themeColor = Colors.green,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (title ?? 'services').tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            (subtitle ?? 'add_services_offer').tr,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
      InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: themeColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Icon(
                Icons.add,
                size: 18,
                color: themeColor,
              ),
              const SizedBox(width: 6),
              Text(
                (buttonText ?? 'add').tr,
                style: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

ImageProvider getImageProviderFromString(String? img) {
  if (img == null || img.isEmpty) {
    return const AssetImage('assets/placeholder.png');
  }
  if (img.startsWith('http') || img.startsWith('https')) {
    return CachedNetworkImageProvider(img);
  }
  return FileImage(File(img));
}

//========================================
// EDIT BUTTON
//========================================
Widget buildEditButton() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.black.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(Icons.edit, size: 18, color: Colors.black87),
        SizedBox(width: 4),
        SranKText(
          TxtName: 'edit'.tr,
          Txtsize: 14,
          Txtfontweight: FontWeight.w600,
        )
      ],
    ),
  );
}

double calculateProfileProgress(JobSeekerProfile profile) {
  int filled = 0;
  int total = 0;

  void check(dynamic value) {
    total++;
    if (value != null) {
      if (value is String && value.trim().isNotEmpty) {
        filled++;
      } else if (value is int) {
        filled++;
      } else if (value is List && value.isNotEmpty) {
        filled++;
      }
    }
  }

  // ✅ Important profile fields only
  check(profile.fullName);
  check(profile.email);
  check(profile.phoneNo);
  check(profile.whatsappNo);
  check(profile.dob);
  check(profile.gender);
  check(profile.education);
  check(profile.experience);
  check(profile.yearsExperience);
  check(profile.currentlyWorking);
  check(profile.jobTitle);
  check(profile.companyName);
  check(profile.monthlySalary);
  check(profile.candidateSkills);
  check(profile.preferredState);
  check(profile.preferredDistrict);
  check(profile.preferredCity);
  check(profile.languagesKnown);
  check(profile.preferredLocation);
  check(profile.resumeFile);
  check(profile.profilePicture);

  if (total == 0) return 0.0;

  return (filled / total).clamp(0.0, 1.0);
}
