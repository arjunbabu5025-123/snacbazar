import 'package:geocoding/geocoding.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:srankbazaar/Comptech.dart';
import 'dart:io';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../../Model/Dynamic/BusinessModel.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:srankbazaar/StateManagement/AdressProvider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'Constant/ConstList.dart';
import 'Constant/ConstantString.dart';
import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'CustomHelperClass/DecorationFuntion.dart';
import 'Model/Dynamic/BusinessImage.dart';
import 'Model/Dynamic/BusinessProfile.dart';
import 'Model/Dynamic/Category.dart';
import 'StateManagement/CustomProvider.dart';
import 'UserRepository.dart';

bool checkUrlFormat(String url) {
  try {
    final uri = Uri.parse(url);
    return uri.isAbsolute;
  } catch (e) {
    return false;
  }
}

List<Category> convertPopularItemsToCategories(List<PopularItem> popularItems) {
  return popularItems.map((item) {
    return Category(
      id: item.id.isEmpty ? "" : item.id,
      categoryName: item.title.isEmpty ? "null" : item.title,
      categoryImage: item.imagePath.isEmpty ? "null" : item.imagePath,
      parentCategory: item.childId.isEmpty ? "null" : item.childId,
      haveChild: item.childId == "1" ? "1" : "0", // Logic for 'haveChild'
      searchText: '', // Empty if not available
      metaDescription:
          item.metaDescription.isEmpty ? "null" : item.metaDescription,
      title: item.title.isEmpty ? "null" : item.title,
      alt: '', // Empty if not available
    );
  }).toList();
}

String otpUrl({required String number, required String otp}) {
  return otpUrl1 + number + otpUrl2 + otp + otpUrl3;
}

bool isValidEmail(String email) {
  final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  return emailRegex.hasMatch(email);
}

String capitalizeFirstLetter({required String str}) {
  try {
    if (str.isEmpty) return '';

    str = str.replaceAll(RegExp(r'[-_/]'), ' ');
    List<String> words = str.split(' ');
    List<String> capitalizedWords = words.map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();
    return capitalizedWords.join(' ');
  } catch (e) {
    return str;
  }
}

String businessListOpenClose(BusinessProfile item, BuildContext context) {
  var currentDay =
      Provider.of<AddressProvider>(context, listen: false).formattedDate;
  try {
    switch (currentDay) {
      case "Sun":
        return item.sunOpen ?? "Close";
      case "Mon":
        return item.monOpen ?? "Close";
      case "Tue":
        return item.tueOpen ?? "Close";
      case "Wed":
        return item.wedOpen ?? "Close";
      case "Thu":
        return item.thurOpen ?? "Close";
      case "Fri":
        return item.friOpen ?? "Close";
      case "Sat":
        return item.satOpen ?? "Close";
      default:
        return "Open";
    }
  } catch (e) {
    return "Open";
  }
}

String getTodayTimeRange(BusinessProfile profile) {
  String today = DateFormat('EEE').format(DateTime.now()); // e.g., "Wed"
  String openTime = "";
  String closeTime = "";

  switch (today) {
    case 'Mon':
      openTime = profile.monOpenTime ?? '';
      closeTime = profile.monCloseTime ?? '';
      break;
    case 'Tue':
      openTime = profile.tueOpenTime ?? '';
      closeTime = profile.tueCloseTime ?? '';
      break;
    case 'Wed':
      openTime = profile.wedOpenTime ?? '';
      closeTime = profile.wedCloseTime ?? '';
      break;
    case 'Thu':
      openTime = profile.thurOpenTime ?? '';
      closeTime = profile.thurCloseTime ?? '';
      break;
    case 'Fri':
      openTime = profile.friOpenTime ?? '';
      closeTime = profile.friCloseTime ?? '';
      break;
    case 'Sat':
      openTime = profile.satOpenTime ?? '';
      closeTime = profile.satCloseTime ?? '';
      break;
    case 'Sun':
      openTime = profile.sunOpenTime ?? '';
      closeTime = profile.sunCloseTime ?? '';
      break;
  }

  // Handle 24 Hours custom case
  if (profile.customHours == "1") {
    return "24 Hours";
  }

  return "$openTime - $closeTime";
}

Widget enquiryBusiness(BuildContext context, BusinessProfile list) {
  final TextEditingController dscController = TextEditingController();
  final theme = Theme.of(context);

  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "sendEnquiryForAboveBusiness".tr,
              style: subSectionTitleText(theme),
              maxLines: 2,
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child:
                  SrankIcon(icon: Icons.clear, color: CustomColor.primaryColor),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoRow(
                  "businessName".tr, list.businessName ?? "", Colors.black87),
              const SizedBox(height: 8),
              if ((list.businessCategoryName ?? "").isNotEmpty)
                _infoRow(
                    "businessCategory".tr,
                    capitalizeFirstLetter(str: list.businessCategoryName!),
                    Colors.teal.shade700),
              if ((list.businessSubCategoryName ?? "").isNotEmpty) ...[
                const SizedBox(height: 8),
                _infoRow(
                    "businessSubCategory".tr,
                    capitalizeFirstLetter(str: list.businessSubCategoryName!),
                    Colors.indigo.shade600),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        /// Enquiry Field
        Text(
          "${"enquiry".tr} *",
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const SizedBox(height: 8),
        FromTextField(
          autofocus: true,
          maxLines: 3,
          controller: dscController,
          hintText: "message_input".tr,
        ),
        const SizedBox(height: 10),

        /// Submit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.send, color: Colors.white),
            label: Text(
              "submitEnquiry".tr,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white),
            ),
            onPressed: () {
              if (dscController.text.trim().isEmpty) {
                SrankBazaar.sendNotificationToUser(
                    userId: list.userId!,
                    title: "enquiry".tr,
                    body: 'dscController.text');

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text("enquiry_required".tr)),
                );
                return;
              }

              SrankBazaar.enquiryRaised(
                list: list,
                desc: dscController.text,
                context: context,
              ).then((response) {
                Navigator.pop(context);
                if (response?.statusCode == 200) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text("enquiry_success".tr)),
                  );
                  SrankBazaar.championUpdate(
                      businessId: list.businessId!,
                      enquirySrankId: UserRepository.getSUID());
                  SrankBazaar.sendNotificationToUser(
                      userId: list.userId!,
                      title: "enquiry".tr,
                      body: dscController.text);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text("enquiry_failure".tr)),
                  );
                }
              });
            },
          ),
        ),
      ],
    ),
  );
}

/// Reusable Info Row
Widget _infoRow(String label, String value, Color color) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 2,
        child: Text(
          "$label:",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: Colors.grey.shade800),
        ),
      ),
      Expanded(
        flex: 3,
        child: Text(value, style: TextStyle(color: color)),
      ),
    ],
  );
}

Future<void> downloadAndOpenPdf(String url) async {
  try {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/downloaded.pdf';
    final dio = Dio();
    await dio.download(url, filePath);
  } catch (e) {}
}

Future<void> launchExternalUrl(
  String url,
) async {
  try {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {}
  } catch (e) {
    debugPrint('Error launching URL: $e');
  }
}

void shareBusinessInfo(BusinessProfile business) {
  final String shareText = '''
📇 *${business.businessName ?? ''}*

🏷 Category: ${business.businessCategoryName ?? ''}
🔖 Sub-Category: ${business.businessSubCategoryName ?? ''}
📍 Address: ${business.fullAddress ?? ''}, ${business.area ?? ''}, ${business.district ?? ''}, ${business.state ?? ''}, ${business.pincode ?? ''}

👤 Contact Person: ${business.contactPersonName ?? ''}
📞 Phone: ${business.mobileNumber ?? ''}
📧 Email: ${business.email ?? ''}
🌐 Website: ${business.website ?? ''}

📝 Description:
${business.description ?? ''}

📎 Brochure:
${business.brochure ?? ''}
''';

  Share.share(shareText);
}
// Show All Week Of Day
// showWeekOfDay(BuildContext context, BusinessProfile profile) {
//   final days = [
//     {'label': 'Mon', 'open': profile.monOpen, 'openTime': profile.monOpenTime, 'closeTime': profile.monCloseTime},
//     {'label': 'Tue', 'open': profile.tueOpen, 'openTime': profile.tueOpenTime, 'closeTime': profile.tueCloseTime},
//     {'label': 'Wed', 'open': profile.wedOpen, 'openTime': profile.wedOpenTime, 'closeTime': profile.wedCloseTime},
//     {'label': 'Thu', 'open': profile.thurOpen, 'openTime': profile.thurOpenTime, 'closeTime': profile.thurCloseTime},
//     {'label': 'Fri', 'open': profile.friOpen, 'openTime': profile.friOpenTime, 'closeTime': profile.friCloseTime},
//     {'label': 'Sat', 'open': profile.satOpen, 'openTime': profile.satOpenTime, 'closeTime': profile.satCloseTime},
//     {'label': 'Sun', 'open': profile.sunOpen, 'openTime': profile.sunOpenTime, 'closeTime': profile.sunCloseTime},
//   ];
//
//   String today = DateFormat('EEE').format(DateTime.now()); // Get short day name (Mon, Tue, Wed, etc.)
//
//   int todayIndex = days.indexWhere((day) => day['label'] == today);
//   List reorderedDays = [];
//   if (todayIndex != -1) {
//     // Days after today
//     reorderedDays = [...days.sublist(todayIndex + 1), ...days.sublist(0, todayIndex)];
//   }
//
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: reorderedDays.map((day) {
//       // Form the display text based on open/close status
//       String statusIcon = day['open'] == "Open" ? "🟢Open" : "🔴Close";
//       String timeText = profile.customHours == "1"
//           ? "    24 Hours"
//           : "    ${day['openTime']} - ${day['closeTime']}";
//
//       return Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4.0),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             // Day label
//             SizedBox(
//               width: 60,  // Adjust width to create space for day
//               child: Text(
//                 "${day['label']}",
//                 style: TextStyle(fontSize: 13, color: Colors.black),
//               ),
//             ),
//             // Status icon (Open/Close)
//             SizedBox(
//               width: 60,  // Adjust space for the icon
//               child: Text(
//                 statusIcon,
//                 style: TextStyle(fontSize: 13, color: Colors.black),
//               ),
//             ),
//             // Time range or 24 Hours
//             Text(
//               timeText,
//               style: TextStyle(fontSize: 13, color: Colors.black),
//             ),
//           ],
//         ),
//       );
//     }).toList(),
//   );
// }
// not show close of day

Column showWeekOfDay(BuildContext context, BusinessProfile profile) {
  final days = [
    {
      'label': 'Mon',
      'open': profile.monOpen,
      'openTime': profile.monOpenTime,
      'closeTime': profile.monCloseTime
    },
    {
      'label': 'Tue',
      'open': profile.tueOpen,
      'openTime': profile.tueOpenTime,
      'closeTime': profile.tueCloseTime
    },
    {
      'label': 'Wed',
      'open': profile.wedOpen,
      'openTime': profile.wedOpenTime,
      'closeTime': profile.wedCloseTime
    },
    {
      'label': 'Thu',
      'open': profile.thurOpen,
      'openTime': profile.thurOpenTime,
      'closeTime': profile.thurCloseTime
    },
    {
      'label': 'Fri',
      'open': profile.friOpen,
      'openTime': profile.friOpenTime,
      'closeTime': profile.friCloseTime
    },
    {
      'label': 'Sat',
      'open': profile.satOpen,
      'openTime': profile.satOpenTime,
      'closeTime': profile.satCloseTime
    },
    {
      'label': 'Sun',
      'open': profile.sunOpen,
      'openTime': profile.sunOpenTime,
      'closeTime': profile.sunCloseTime
    },
  ];

  String today = DateFormat('EEE')
      .format(DateTime.now()); // Get short day name (Mon, Tue, Wed, etc.)

  int todayIndex = days.indexWhere((day) => day['label'] == today);

  List reorderedDays = [];
  if (todayIndex != -1) {
    reorderedDays = [
      ...days.sublist(todayIndex + 1),
      ...days.sublist(0, todayIndex)
    ];
  }

  reorderedDays = reorderedDays.where((day) => day['open'] == "Open").toList();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: reorderedDays.map((day) {
      String statusIcon = day['open'] == "Open" ? "🟢Open" : "🔴Close";
      String timeText = profile.customHours == "1"
          ? " 24 Hours"
          : " ${day['openTime']} - ${day['closeTime']}";

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Day label
            SizedBox(
              width: 45, // Adjust width to create space for the day
              child: Text(
                "${day['label']}",
                style: TextStyle(fontSize: 13, color: Colors.black),
              ),
            ),
            // Status icon (Open/Close)
            SizedBox(
              width: 60, // Adjust space for the icon
              child: Text(
                statusIcon,
                style: TextStyle(fontSize: 13, color: Colors.black),
              ),
            ),
            // Time range or "24 Hours"
            Text(
              timeText,
              style: TextStyle(fontSize: 13, color: Colors.black),
            ),
          ],
        ),
      );
    }).toList(),
  );
}

Widget showPaymentMethod(BuildContext context, List<String> paymentModes) {
  List<String> itemsToShow = paymentModes.length > 1
      ? paymentModes.sublist(1) // Skip first item
      : paymentModes;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var item in itemsToShow)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              const Icon(Icons.check, size: 16, color: Colors.green),
              const SizedBox(width: 6),
              Expanded(
                child: SranKText(
                  TxtName: item,
                  Txtsize: 14,
                  TxtColor: Colors.black,
                  Txtfontweight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class GradientCardModel {
  final String title;
  final String path;
  final List<Color> gradientColors;

  GradientCardModel(
      {required this.title, required this.gradientColors, required this.path});
}

final List<GradientCardModel> serviceList = [
  GradientCardModel(
      path: 'assets/lottie/Animation - 1745315652989.json',
      title: "doctor_consult".tr,
      gradientColors: [
        Color(0xFF43CEA2),
        Color(0xFF185A9D)
      ] // Cool aqua to deep blue, // Aqua Gradient
      ),
  GradientCardModel(
    path: 'assets/lottie/Animation - 1745313423660.json',
    title: "rent_hire".tr,
    gradientColors: [Color(0xFFB2FEFA), Color(0xFF0ED2F7)], // Soft Sunset
  ),
  GradientCardModel(
      path: "assets/lottie/Animation - 1745314823676.json",
      title: "real_estate".tr,
      gradientColors: [
        Color(0xFF8360C3),
        Color(0xFF2EBF91)
      ] // Soft peach to baby pink (as requested), // Fresh Lime
      ),
  GradientCardModel(
    path: "assets/lottie/Animation - 1745315131643.json",
    title: "digital_marketing".tr,
    gradientColors: [Color(0xFFFAD0C4), Color(0xFFFFD1FF)], // Rose Cotton
  ),
  GradientCardModel(
    path: "assets/lottie/Animation - 1745321231819.json",
    title: "business_consult".tr,
    gradientColors: [Color(0xFFBFF098), Color(0xFF6FD6FF)], // Rose Cotton
  ),
  GradientCardModel(
    path: "assets/lottie/Animation - 1745322268131.json",
    title: "app_web_development".tr,
    gradientColors: [Color(0xFFFFECD2), Color(0xFFFCB69F)], // Rose Cotton
  ),
];
Widget gradientServiceCard(GradientCardModel model) {
  return Container(
    width: 160,
    margin: const EdgeInsets.symmetric(
      horizontal: 8,
    ),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(
        colors: model.gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: model.gradientColors.last.withOpacity(0.3),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Lottie.asset(
            model.path,
            fit: BoxFit.contain,
            repeat: true,
          ),
        ),
        const SizedBox(height: 8),
        SranKText(
          textAlign: TextAlign.center,
          TxtName: model.title,
          Txtsize: 14,
          Txtfontweight: FontWeight.bold,
        ),
      ],
    ),
  );
}

Widget _dotContainer({required bool isActive}) {
  return AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    margin: const EdgeInsets.symmetric(horizontal: 4.0),
    height: 5.0,
    width: isActive ? 10.0 : 5.0,
    decoration: BoxDecoration(
      color: isActive ? color[600] : color[300],
      borderRadius: BorderRadius.circular(4.0),
    ),
  );
}

Widget bannerTopShow(List<String> imageUrls) {
  return Consumer<CarouselProvider>(
    builder: (context, carouselProvider, child) {
      return Column(
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CarouselSlider.builder(
                itemCount: imageUrls.length,
                itemBuilder: (context, index, realIndex) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedImage(
                        imageUrl: imageUrls[index],
                        fit: BoxFit.fill,
                        width: double.infinity,
                      ),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: 170,
                  autoPlay: imageUrls.length > 1,
                  enlargeCenterPage: true,
                  viewportFraction: 1,
                  onPageChanged: (index, reason) {
                    carouselProvider.updateTopIndex(index);
                  },
                ),
              ),
              Positioned(
                bottom: 3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: imageUrls.asMap().entries.map((entry) {
                    bool isActive =
                        carouselProvider.currentTopIndex == entry.key;
                    return _dotContainer(isActive: isActive);
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

Widget bannerMiddleShow(List<String> imageUrls) {
  return Consumer<CarouselProvider>(
    builder: (context, carouselProvider, child) {
      return Column(
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CarouselSlider.builder(
                itemCount: imageUrls.length,
                itemBuilder: (context, index, realIndex) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedImage(
                        imageUrl: imageUrls[index],
                        fit: BoxFit.fill,
                        width: double.infinity,
                      ),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: 300,
                  autoPlay: imageUrls.length > 1,
                  enlargeCenterPage: true,
                  viewportFraction: 0.9,
                  onPageChanged: (index, reason) {
                    carouselProvider.updateTopIndex(index);
                  },
                ),
              ),
              Positioned(
                bottom: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: imageUrls.asMap().entries.map((entry) {
                    bool isActive =
                        carouselProvider.currentBottomIndex == entry.key;
                    return _dotContainer(isActive: isActive);
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

// Widget bannerMiddleShow(List<String> imageUrls) {
//   return Consumer<CarouselProvider>(
//     builder: (context, carouselProvider, child) {
//       return Stack(
//         alignment: Alignment.bottomCenter,
//         children: [
//           CarouselSlider.builder(
//             itemCount: imageUrls.length,
//             itemBuilder: (context, index, realIndex) {
//               return Container(
//                 margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(16),
//                   child: CachedImage(
//                     imageUrl: imageUrls[index],
//                     fit: BoxFit.fill,
//                     width: double.infinity,
//                     height: double.infinity,
//                   ),
//                 ),
//               );
//             },
//             options: CarouselOptions(
//               height: 300,
//               autoPlay: true,
//               enlargeCenterPage: true,
//               aspectRatio: 1,
//               viewportFraction: 0.8,
//               onPageChanged: (index, reason) {
//                 carouselProvider.updateBottomIndex(index);
//               },
//             ),
//           ),
//           Positioned(
//             bottom: 5,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: imageUrls.asMap().entries.map((entry) {
//                 bool isActive = carouselProvider.currentBottomIndex == entry.key;
//                 return AnimatedContainer(
//                   duration: const Duration(milliseconds: 300),
//                   margin: const EdgeInsets.symmetric(horizontal: 4.0),
//                   height: 4.0,
//                   width: isActive ? 30.0 : 10.0,
//                   decoration: BoxDecoration(
//                     color: isActive ? color[600] : Colors.grey,
//                     borderRadius: BorderRadius.circular(4.0),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//         ],
//       );
//     },
//   );
// }

Widget bannerBottomShow(List<String> imageUrls) {
  return Consumer<CarouselProvider>(
    builder: (context, carouselProvider, child) {
      return Column(
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CarouselSlider.builder(
                itemCount: imageUrls.length,
                itemBuilder: (context, index, realIndex) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedImage(
                        imageUrl: imageUrls[index],
                        fit: BoxFit.fill,
                        width: double.infinity,
                      ),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: 170,
                  autoPlay: imageUrls.length > 1,
                  enlargeCenterPage: true,
                  viewportFraction: 1,
                  onPageChanged: (index, reason) {
                    carouselProvider.updateTopIndex(index);
                  },
                ),
              ),
              Positioned(
                bottom: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: imageUrls.asMap().entries.map((entry) {
                    bool isActive =
                        carouselProvider.currentBottomIndex == entry.key;
                    return _dotContainer(isActive: isActive);
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

Widget bannerServiceShow(List<String> imageUrls) {
  return Consumer<CarouselProvider>(
    builder: (context, carouselProvider, child) {
      return Column(
        children: [
          CarouselSlider.builder(
            itemCount: imageUrls.length,
            itemBuilder: (context, index, realIndex) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedImage(
                    imageUrl: imageUrls[index],
                    fit: BoxFit.fill,
                    width: double.infinity,
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: 170,
              autoPlay: imageUrls.length > 1,
              enlargeCenterPage: true,
              viewportFraction: 1,
              onPageChanged: (index, reason) {
                carouselProvider.updateServicesIndex(index);
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: imageUrls.asMap().entries.map((entry) {
              bool isActive =
                  carouselProvider.currentServicesIndex == entry.key;
              return _dotContainer(isActive: isActive);
            }).toList(),
          ),
        ],
      );
    },
  );
}

Widget bannerSubCategoryShow(List<String> imageUrls) {
  return Consumer<CarouselProvider>(
    builder: (context, carouselProvider, child) {
      return Column(
        children: [
          CarouselSlider.builder(
            itemCount: imageUrls.length,
            itemBuilder: (context, index, realIndex) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedImage(
                    imageUrl: imageUrls[index],
                    fit: BoxFit.fill,
                    width: double.infinity,
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: 170,
              autoPlay: imageUrls.length > 1,
              enlargeCenterPage: true,
              viewportFraction: 1,
              onPageChanged: (index, reason) {
                carouselProvider.updateSubIndex(index);
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: imageUrls.asMap().entries.map((entry) {
              bool isActive = carouselProvider.currentSubIndex == entry.key;
              return _dotContainer(isActive: isActive);
            }).toList(),
          ),
        ],
      );
    },
  );
}

Widget bannerBusinessShow(List<String> imageUrls) {
  return Consumer<CarouselProvider>(
    builder: (context, carouselProvider, child) {
      return Stack(
        alignment: Alignment.bottomCenter,
        children: [
          CarouselSlider.builder(
            itemCount: imageUrls.length,
            itemBuilder: (context, index, realIndex) {
              return CachedImage(
                imageUrl: imageUrls[index],
                fit: BoxFit.fill,
                width: double.infinity,
              );
            },
            options: CarouselOptions(
              autoPlay: imageUrls.length > 1,
              viewportFraction: 1.0,
              height: double.infinity,
              onPageChanged: (index, reason) {
                carouselProvider.updateBusinessIndex(index);
              },
            ),
          ),
          // Indicator Positioned at Bottom
          Positioned(
            bottom: 4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: imageUrls.asMap().entries.map((entry) {
                bool isActive =
                    carouselProvider.currentBusinessIndex == entry.key;
                return _dotContainer(isActive: isActive);
              }).toList(),
            ),
          ),
        ],
      );
    },
  );
}

List<String> addListBusinessMess = [
  'add_basic_business_details',
  'add_open_hour_details',
  'upload_business_details',
  'add_services_provide',
  'add_product',
  'check_your_fill_data',
];

String formatTime(TimeOfDay? time) {
  if (time == null) return "-- : --";
  final hour = time.hourOfPeriod.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? "AM" : "PM";
  return "$hour:$minute $period";
}

Widget bannerTextShow(BuildContext context, List<String> data, Color color) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        // <-- Important
        child: CarouselSlider(
          items: data.map((text) {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                text.tr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            );
          }).toList(),
          options: CarouselOptions(
            height: 30,
            autoPlay: true,
            autoPlayInterval: Duration(seconds: 2),
            viewportFraction: 1.0,
            enlargeCenterPage: false,
            scrollDirection: Axis.vertical,
            disableCenter: true,
            pauseAutoPlayOnTouch: true,
          ),
        ),
      ),
    ],
  );
}

String getCurrentPlatform() {
  if (Platform.isAndroid) {
    return 'Android';
  } else if (Platform.isIOS) {
    return 'iOS';
  } else if (Platform.isMacOS) {
    return 'macOS';
  } else if (Platform.isWindows) {
    return 'Windows';
  } else if (Platform.isLinux) {
    return 'Linux';
  } else {
    return 'Unknown';
  }
}

String formatModes(Iterable<String> modes) {
  return modes.map((m) => m.trim().toUpperCase()).join(',');
}

Widget showBusinessList(BuildContext context, BusinessModel business) {
  return Container(
    height: 190, // 160 → 190 because bottom bar added
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.transparent,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 32), // space for bottom bar
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: Colors.grey.withOpacity(0.28),
                width: 1.2,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
                topRight: Radius.circular(0),
                bottomLeft: Radius.circular(0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                )
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 120,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(0),
                    ),
                    image: DecorationImage(
                      image: NetworkImage(
                        business.businessImage != null &&
                                business.businessImage!.isNotEmpty
                            ? business.businessImage!
                            : 'https://via.placeholder.com/120',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('${business.businessName}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            "business_type_label".trParams({
                              "type": business.businessType.toString(),
                            }),
                            style: const TextStyle(fontSize: 14),
                          ),

                          SranKText(
                            TxtName: "business_category_label".trParams({
                              "category": business.businessCategoryName.toString(),
                            }),
                            Txtsize: 14,
                            Txtfontweight: FontWeight.normal,
                          ),

                          Text(
                            "phone_label".trParams({
                              "phone": business.mobileNumber.toString(),
                            }),
                            style: const TextStyle(fontSize: 14),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// Status Badge (top-left)
        Positioned(
          top: 4,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: business.status != 'pending'
                  ? Colors.green.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: buildStatusBadge(business.status!),
          ),
        ),
      ],
    ),
  );
}

Widget addBusinessList(BusinessModel business) {
  return Container(
    // ❌ height: 100,  // REMOVE THIS
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.green.shade50,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.green.withOpacity(0.2),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start, // ✅ important
          children: [
            // Left Image
            Container(
              width: 100,
              height: 100, // image fixed rahe
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                image: DecorationImage(
                  image: NetworkImage(
                    business.businessImage != null &&
                        business.businessImage!.isNotEmpty
                        ? business.businessImage!
                        : 'https://via.placeholder.com/120',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Business Details (AUTO EXPAND)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // ✅ auto height
                  children: [
                    SranKText(
                      TxtName: business.businessName!,
                      Txtsize: 14,
                      maxLines: 2, // now expands
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "business_type_label".trParams({
                        "type": business.businessType.toString(),
                      }),
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "phone_label".trParams({
                        "phone": business.mobileNumber.toString(),
                      }),
                      style: const TextStyle(fontSize: 11),
                    ),

                  ],
                ),
              ),
            ),
          ],
        ),

        /// STATUS BADGE
        Positioned(
          top: 4,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: business.status != 'pending'
                  ? Colors.green.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: buildStatusBadge(business.status!),
          ),
        ),

        /// EDIT BUTTON
        Positioned(
          top: 4,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.edit, size: 18, color: Colors.black87),
                SizedBox(width: 4),
                Text(
                  "edit".tr,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}


Widget buildStatusBadge(String status) {
  Color iconColor;
  String label;

  switch (status.toLowerCase()) {
    case 'approved':
      iconColor = Colors.green;
      label = 'Verified';
      break;
    case 'pending':
      iconColor = Colors.orange;
      label = 'Pending';
      break;
    case 'deleted':
      iconColor = Colors.red;
      label = 'Deleted';
      break;
    default:
      iconColor = Colors.grey;
      label = 'Unknown';
  }

  return Row(
    children: [
      Icon(Icons.check_circle, size: 18, color: iconColor),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

Widget businessphotoShow(BuildContext context, List<BusinessImage> images) {
  if (images.isEmpty) {
    return Center(child: SranKText(TxtName: "no_photos_available".tr));
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MasonryGridView.count(
        padding: const EdgeInsets.only(top: 8),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        itemCount: images.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FullScreenImageViewer(
                    images: images,
                    initialIndex: index,
                  ),
                ),
              );
            },
            child: ClipRRect(
              child: checkUrlFormat(images[index].businessImage)
                  ? CachedImage(
                      imageUrl: images[index].businessImage,
                      fit: BoxFit.cover,
                      height: 150,
                      width: double.infinity,
                    )
                  : Image.asset(
                      images[index].businessImage,
                      fit: BoxFit.cover,
                    ),
            ),
          );
        },
      ),
    ],
  );
}

void openFileUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri,
        mode: LaunchMode
            .externalApplication); // Opens PDF in browser or external app
  } else {
    throw 'Could not launch $url';
  }
}

Future<PlatformFile?> pickSingleFile({
  List<String> allowedExtensions = const ['pdf', 'doc', 'docx'],
}) async {
  try {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.files.first;
    }
  } catch (e) {}

  return null;
}

Widget buildMultiSelectChips({
  required String label,
  required List<String> options,
  required List<String> selectedList,
  required Function(String) onToggle,
  String? errorText,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      Wrap(
        spacing: 4,
        children: options.map((type) {
          final isSelected = selectedList.contains(type);
          return FilterChip(
            showCheckmark: false,
            label: Text(type),
            selected: isSelected,
            selectedColor: Colors.blue.shade100,
            checkmarkColor: Colors.blue.shade900,
            onSelected: (_) => onToggle(type),
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.blue.shade900 : Colors.black,
              fontSize: 11,
            ),
            backgroundColor: Colors.grey.shade100,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          );
        }).toList(),
      ),
      if (errorText != null)
        Text(
          errorText,
          style: TextStyle(color: Colors.red.shade700, fontSize: 11),
        ),
    ],
  );
}

Widget listSkills(String data,
    {VoidCallback? onAdd, bool addCallBackShow = false}) {
  List<String> skills = data
      .split(',')
      .map((e) => e.trim())
      .where((element) => element.isNotEmpty)
      .toList();

  return Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      ...skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            border: Border.all(color: Colors.blue.shade300),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            capitalizeFirstLetter(str: skill),
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }),
      addCallBackShow
          ? GestureDetector(
              onTap: onAdd,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.blue.shade300),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: Colors.blue),
                    SizedBox(width: 6),
                    Text(
                      'add_skill'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Container(),
    ],
  );
}

String skillsToString(List<String> skills) {
  return '${skills.map((e) => e.trim()).where((e) => e.isNotEmpty).join(',')},';
}

bool parseYesNo(String value) {
  String input = value.trim().toLowerCase();

  if (input == 'yes') return true;
  if (input == 'no') return false;

  return false; // invalid input
}

String generate4DigitOtp() {
  final random = Random();
  final otp = random.nextInt(9000) + 1000; // Ensures 1000–9999 range
  return otp.toString();
}

Future<void> showYearPickerDialog({
  required BuildContext context,
  required TextEditingController controller,
  int startYear = 1900,
  int endYear = 2025,
}) async {
  final currentYear = DateTime.now().year;
  int selectedYear = int.tryParse(controller.text) ?? currentYear;

  await showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: Colors.white,
    builder: (BuildContext context) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              "select_establishment_year".tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: endYear - startYear + 1,
              itemBuilder: (context, index) {
                final year = endYear - index; // descending
                final isSelected = year == selectedYear;

                return ListTile(
                  title: Text(
                    year.toString(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.blue : Colors.black87,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Colors.blue)
                      : null,
                  onTap: () {
                    controller.text = year.toString();
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
        ],
      );
    },
  );
}

class ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  final String imageUrl;

  const ProfileCard({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(imageUrl),
              backgroundColor: Colors.grey.shade200,
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.email, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  email,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  phone,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String extractFileName(String url) {
  final parts = url.split('/');
  final lastPart =
      parts.last; // e.g., "1752824941_Dart-for-Flutter-Cheat-Sheet.pdf"
  final underscoreIndex = lastPart.indexOf('_');
  if (underscoreIndex != -1 && underscoreIndex < lastPart.length - 1) {
    return lastPart.substring(underscoreIndex + 1); // from after "_"
  }
  return lastPart; // fallback to whole if no "_"
}

Future<bool> requestStoragePermission() async {
  if (await Permission.storage.isGranted) {
    return true;
  }

  if (await Permission.photos.isGranted) {
    return true;
  }

  if (await Permission.mediaLibrary.isGranted) {
    return true;
  }

  // Android 13+ ke liye
  if (await Permission.photos.request().isGranted ||
      await Permission.mediaLibrary.request().isGranted) {
    return true;
  }

  // Android 10 aur neeche ke liye
  if (await Permission.storage.request().isGranted) {
    return true;
  }

  return false;
}

Future<void> downloadImage(
    BuildContext context, int index, ScreenshotController controller) async {
  try {
    final Uint8List? imageBytes = await controller.capture();
    if (imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("failed_capture_poster".tr)));
      return;
    }

    bool isPermissionGranted = await requestStoragePermission();

    if (!isPermissionGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("storage_permission_denied".tr)));
      return;
    }

    final result = await ImageGallerySaverPlus.saveImage(
      imageBytes,
      name: "poster_${DateTime.now().millisecondsSinceEpoch}",
      quality: 80,
    );

    if (result['isSuccess'] == true || result['filePath'] != null) {
      Get.snackbar("image".tr, "poster_saved_gallery".tr);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("failed_save_poster".tr)));
    }
  } catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("failed_save_poster".tr)));
  }
}

String formatChatDate(String timestamp) {
  final now = DateTime.now();
  final msgDate = DateTime.parse(timestamp);

  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final msgDay = DateTime(msgDate.year, msgDate.month, msgDate.day);

  if (msgDay == today) {
    // Aaj ka message
    return DateFormat('HH:mm').format(msgDate);
  } else if (msgDay == yesterday) {
    // Kal ka message
    return "Yesterday";
  } else {
    // Usse purana
    return DateFormat('dd/MM/yyyy').format(msgDate);
  }
}

String getFullImageUrl(String imageUrl) {
  if (imageUrl.startsWith('http')) {
    return imageUrl;
  } else {
    return 'https://srankbazaar.com$imageUrl';
  }
}

String formatPhoneNumber(String number) {
  // सभी non-digit characters हटाएं
  String digitsOnly = number.replaceAll(RegExp(r'\D'), '');

  // अगर आप country code (+44) हटाना चाहते हैं और सिर्फ last 10 digits चाहिए
  if (digitsOnly.length > 10) {
    digitsOnly = digitsOnly.substring(digitsOnly.length - 10);
  }

  return digitsOnly;
}

String getFormattedAddress(Placemark? placemark) {
  if (placemark == null) return "please_wait".tr;

  final parts = [
    placemark.subLocality,
    placemark.locality,
    placemark.administrativeArea,
  ];

  // sirf non-empty values rakhega
  return parts.where((e) => e != null && e.trim().isNotEmpty).join(", ");
}
