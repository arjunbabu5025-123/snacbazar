import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:apple_maps_flutter/apple_maps_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:srankbazaar/CustomWidget/BottomSheets.dart';
import 'package:srankbazaar/CustomWidget/SrankPage.dart';
import '../../../Chat/Model/chatModel.dart';
import '../../../CustomHelperClass/CustomWidget.dart';
import '../../../CustomWidget/CachedImage.dart';
import '../../../CustomWidget/CustomDivider.dart';
import '../../../Model/Dynamic/BusinessImage.dart';
import '../../../Model/Dynamic/BusinessModel.dart';
import '../../../Model/Dynamic/hoursModel.dart';
import '../../../StateManagement/AdressProvider.dart';
import '../../../StateManagement/CustomScrollProvider.dart';
import '../../../StateManagement/UpdateFlowChartProvider.dart';
import '../../../UserRepository.dart';

import 'dart:ui' as ui;
import 'package:latlong2/latlong.dart' as fm; // 👈 flutter_map LatLng alias
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as am;

import '../../AccountSetting/BackEnd/AccountProvider.dart';
import 'Map.dart'; // 👈 Apple map LatLng alias

class MyBusinessDetails extends StatefulWidget {
  const MyBusinessDetails({super.key});

  @override
  State<MyBusinessDetails> createState() => _MyBusinessDetailsState();
}

class _MyBusinessDetailsState extends State<MyBusinessDetails> {
  late final BusinessModel business;
  BusinessTiming? businessHour;
  List<BusinessImage> businessImg = [];
  List<BusinessService> businessServ = [];
  List<BusinessProduct> businessPro = [];
  // late final RatingCounts businessRat;
  int selectedSegment = 0;
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: selectedSegment);
    final Map arguments = Get.arguments ?? {};
    business = arguments['/myBusinessInfo'];
    businessHour = arguments['/myBusinessHours'];
    businessImg = arguments['/myBusinessImages'] ?? [];
    businessServ = arguments['/myBusinessServices'] ?? [];
    businessPro = arguments['/myBusinessProduct'] ?? [];
    // businessRat = arguments['/myBusinessRating'];
  }

  Widget buildSegmentLabel(String text, int index) {
    bool isSelected = selectedSegment == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? CupertinoColors.white : CustomColor.hometopBars,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        ),
      ),
    );
  }

  late PageController _pageController;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptivePage(
      bottomNavigationBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: CupertinoSegmentedControl<int>(
          borderColor: CustomColor.hometopBars,
          selectedColor: CustomColor.hometopBars,
          unselectedColor: CupertinoColors.white,
          pressedColor: CustomColor.hometopBars.withOpacity(0.2),
          groupValue: selectedSegment,
          children: {
            0: buildSegmentLabel('overview'.tr, 0),
            1: buildSegmentLabel('abouts'.tr, 1),
            2: buildSegmentLabel('services'.tr, 2),
            3: buildSegmentLabel('lead'.tr, 3),
          },
          onValueChanged: (value) {
            setState(() => selectedSegment = value);
            _pageController.animateToPage(
              value,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
        ),
      ),
      previousPageTitle: 'myBusiness'.tr,
      title: business.businessName!,
      child: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => selectedSegment = index);
        },
        children: [
          overviewSection(),
          aboutSection(),
          servicesSection(),
          leadSection(),
        ],
      ),
    );
  }

  late AppleMapController mapController;

  void _onMapCreated(AppleMapController controller) {
    mapController = controller;
  }

  Widget overviewSection() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionHeader(
              title: 'BusinessDetails'.tr,
              onEdit: () {
                Get.toNamed(Routes.addBusinessList, arguments: {
                  "/title": "business_update".tr,
                  "/business": business,
                  "/businessHour": businessHour,
                  "/businessImg": businessImg,
                  "/businessServ": businessServ,
                  "/businessPro": businessPro,
                  "/goto": 0,
                });
              },
            ),
            CustomDivider(),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: (business.businessImage != null &&
                          business.businessImage!.isNotEmpty)
                      ? CachedImage(
                          imageUrl: business.businessImage,
                          height: 100,
                          width: 100,
                          borderRadius: BorderRadius.circular(8),
                        )
                      : Container(
                          height: 100,
                          width: 100,
                          color: Colors.grey.shade300,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _titleValue1("type".tr, business.businessType),
                      _titleValue1("id".tr, business.businessId),
                      _titleValue1("email".tr, business.email,data: business.emailVerifed),
                      _titleValue1("phone".tr, business.mobileNumber),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _titleValue("address".tr,
                "${business.fullAddress}, ${business.district}, ${business.state}, ${business.pincode}"),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left side info
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SranKText(
                          TxtName: 'business_Location'.tr,
                          Txtsize: 12,
                          Txtfontweight: FontWeight.w600,
                          TxtColor: Colors.green[800],
                        ),
                        const SizedBox(height: 4),
                        SranKText(
                          TxtName: business.businessName ?? '',
                          Txtsize: 16,
                          Txtfontweight: FontWeight.bold,
                          TxtColor: Colors.black87,
                        ),
                        const SizedBox(height: 6),
                        SranKText(
                          TxtName:
                              'registered_location_info'.tr,
                          Txtsize: 11,
                          textlength: 200,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          TxtColor: Colors.green[600],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    flex: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        height: 120,
                        child: Platform.isIOS
                            ? am.AppleMap(
                                onMapCreated: _onMapCreated,
                                mapType: am.MapType.standard,
                                annotations: {
                                  am.Annotation(
                                    annotationId: am.AnnotationId(
                                        business.businessName ?? 'marker'),
                                    position: am.LatLng(
                                      // 👈 Apple Map LatLng
                                      double.tryParse(
                                              business.gpsLatitude ?? '') ??
                                          0.0,
                                      double.tryParse(
                                              business.gpsLongitude ?? '') ??
                                          0.0,
                                    ),
                                    icon: am.BitmapDescriptor
                                        .markerAnnotationWithHue(
                                            am.BitmapDescriptor.hueBlue),
                                    draggable: false,
                                  ),
                                },
                                initialCameraPosition: am.CameraPosition(
                                  target: am.LatLng(
                                    double.tryParse(
                                            business.gpsLatitude ?? '') ??
                                        0.0,
                                    double.tryParse(
                                            business.gpsLongitude ?? '') ??
                                        0.0,
                                  ),
                                  zoom: 17,
                                ),
                                onTap: (am.LatLng tappedLocation) {
                                  return;
                                  onSheetShowContents(context, _goMap());
                                },
                              )
                            : FlutterMap(
                                options: MapOptions(
                                  onTap: (TapPosition, LagLat) {
                                    return;
                                    onSheetShowContents(context, _goMap());
                                  },
                                  initialCenter: fm.LatLng(
                                    // 👈 flutter_map LatLng
                                    double.tryParse(
                                            business.gpsLatitude ?? '') ??
                                        0.0,
                                    double.tryParse(
                                            business.gpsLongitude ?? '') ??
                                        0.0,
                                  ),
                                  initialZoom: 15,
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate:
                                        "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                                    subdomains: const ['a', 'b', 'c'],
                                  ),
                                  MarkerLayer(
                                    markers: [
                                      Marker(
                                        point: fm.LatLng(
                                          double.tryParse(
                                                  business.gpsLatitude ?? '') ??
                                              0.0,
                                          double.tryParse(
                                                  business.gpsLongitude ??
                                                      '') ??
                                              0.0,
                                        ),
                                        width: 40,
                                        height: 40,
                                        child: const Icon(
                                          Icons.location_pin,
                                          color: Colors.red,
                                          size: 40,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  // Expanded(
                  //   flex: 1,
                  //   child: ClipRRect(
                  //     borderRadius: BorderRadius.circular(16),
                  //     child: SizedBox(
                  //       height: 120,
                  //       child: FutureBuilder<Uint8List>(
                  //         future: createMarkerWithText(
                  //           imageUrl: business.businessImage ?? '',
                  //           label: business.businessName ?? '',
                  //           width: 100,
                  //           height: 100,
                  //           fontSize: 100,
                  //         ),
                  //         builder: (context, snapshot) {
                  //           if (!snapshot.hasData) {
                  //             return const Center(child: PlatformProgress());
                  //           }
                  //           return AppleMap(
                  //             onMapCreated: _onMapCreated,
                  //             mapType: MapType.standard,
                  //             annotations: {
                  //               Annotation(
                  //                 annotationId: AnnotationId(business.businessName ?? 'marker'),
                  //                 position: LatLng(
                  //                   double.tryParse(business.gpsLatitude ?? '') ?? 0.0,
                  //                   double.tryParse(business.gpsLongitude ?? '') ?? 0.0,
                  //                 ),
                  //                 icon: BitmapDescriptor.fromBytes(snapshot.data!),
                  //                 draggable: false,
                  //               ),
                  //             },
                  //             initialCameraPosition: CameraPosition(
                  //               target: LatLng(
                  //                 double.tryParse(business.gpsLatitude ?? '') ?? 0.0,
                  //                 double.tryParse(business.gpsLongitude ?? '') ?? 0.0,
                  //               ),
                  //               zoom: 16,
                  //             ),
                  //             onTap: (LatLng tappedLocation){
                  //           onSheetShowContents(context, _goMap());
                  //             },
                  //           );
                  //         },
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            _titleValue("category".tr,
                capitalizeFirstLetter(str: business.businessCategoryName!)),
            _titleValue("subcategory".tr,
                capitalizeFirstLetter(str: business.businessSubCategoryName!)),
            _titleValue("whatsapp".tr, business.whatsappNumber),
            _titleValue("contact_person".tr, business.contactPersonName),
            _titleValue("tagline".tr, business.tagLine),
            _titleValue("description".tr, business.description),
            _titleValue("rating".tr, business.rating),
            _titleValue("established".tr, business.yearOfEstablishment),
            _titleValue("facebook".tr, business.facebookLink),
            _titleValue("instagram".tr, business.instagramLink),
            _titleValue("twitter".tr, business.twitterLink),
            _titleValue("linkedin".tr, business.linkedinLink),
            _titleValue("payment_mode".tr, business.modePayment),
            _titleValue("gstin".tr, business.gstin),
            _titleValue("created_at".tr, business.createAt),
            GestureDetector(
                onTap: (){
                  UrlHelper.openUrl(
                      context, business.website ?? 'https://www.srankbazaar.com/');
                },
                child: _titleValue("website".tr, business.website,valueColor: Colors.green.shade500)),
            SizedBox(
              height: 25,
            ),
            review(context),
            SizedBox(
              height: 20,
            )
          ],
        ),
      ),
    );
  }

  Future<Uint8List> createMarkerWithText({
    required String imageUrl,
    required String label,
    double width = 80,
    double height = 100,
    double fontSize = 14,
  }) async {
    // Load image from network
    final ByteData data =
        await NetworkAssetBundle(Uri.parse(imageUrl)).load("");
    final Uint8List bytes = data.buffer.asUint8List();
    final ui.Codec codec =
        await ui.instantiateImageCodec(bytes, targetWidth: width.toInt());
    final ui.FrameInfo fi = await codec.getNextFrame();
    final ui.Image image = fi.image;

    // Create a canvas to draw both icon and text
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

    // Draw the icon image
    canvas.drawImage(
        image, Offset((width - image.width.toDouble()) / 2, 0), Paint());

    // Draw the text below the icon
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
            color: Colors.black,
            fontSize: fontSize,
            fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '...',
    );
    textPainter.layout(minWidth: 0, maxWidth: width);
    textPainter.paint(canvas,
        Offset((width - textPainter.width) / 2, image.height.toDouble() + 4));

    // Convert canvas to Uint8List
    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Widget aboutSection() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionHeader(
              title: 'businessHours'.tr,
              onEdit: () {
                Get.toNamed(Routes.addBusinessList, arguments: {
                  "/title": "business_update".tr,
                  "/business": business,
                  "/businessHour": businessHour,
                  "/businessImg": businessImg,
                  "/businessServ": businessServ,
                  "/businessPro": businessPro,
                  "/goto": 1,
                });
              },
            ),
            CustomDivider(),
            const SizedBox(height: 8),
            businessTimingWidget(businessHour),
            SizedBox(
              height: 25,
            ),
            sectionHeader(
              title: 'business_images'.tr,
              onEdit: () {
                Get.toNamed(Routes.addBusinessList, arguments: {
                  "/title": "business_update".tr,
                  "/business": business,
                  "/businessHour": businessHour,
                  "/businessImg": businessImg,
                  "/businessServ": businessServ,
                  "/businessPro": businessPro,
                  "/goto": 2,
                });
              },
            ),
            CustomDivider(),
            const SizedBox(height: 8),
            businessphotoShow(context, businessImg),
            SizedBox(
              height: 20,
            )
          ],
        ),
      ),
    );
  }

  Widget servicesSection() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionHeader(
              title: 'business_services'.tr,
              onEdit: () {
                Get.toNamed(Routes.addBusinessList, arguments: {
                  "/title": "business_update".tr,
                  "/business": business,
                  "/businessHour": businessHour,
                  "/businessImg": businessImg,
                  "/businessServ": businessServ,
                  "/businessPro": businessPro,
                  "/goto": 3,
                });
              },
            ),
            CustomDivider(),
            _servicesShow(businessServ),
            SizedBox(
              height: 25,
            ),
            sectionHeader(
              button: false,
              title: 'business_products'.tr,
              onEdit: () {},
            ),
            CustomDivider(),
            _productsShow(businessPro),
            SizedBox(
              height: 20,
            )
          ],
        ),
      ),
    );
  }

  List<String> parseIds(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(jsonString);

      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }


  Widget leadSection() {
    return Consumer<ScrollStateProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final campaigns = provider.campaignData?.data.campaigns ?? [];
        final users = provider.campaignData?.data.users ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...users.map((user) {
                final List<String> interactions = [];

                for (final campaign in campaigns) {
                  final callIds = parseIds(campaign.callSrankId);
                  final clickedIds = parseIds(campaign.clickedSrankId);
                  final enquiryIds = parseIds(campaign.enquirySrankId);

                  if (callIds.contains(user.srankId) &&
                      !interactions.contains("Called")) {
                    interactions.add("Called");
                  }

                  if (clickedIds.contains(user.srankId) &&
                      !interactions.contains("Clicked")) {
                    interactions.add("Clicked");
                  }

                  if (enquiryIds.contains(user.srankId) &&
                      !interactions.contains("Enquired")) {
                    interactions.add("Enquired");
                  }
                }

                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedImage(
                              imageUrl: getFullImageUrl(user.photo),
                              width: 70,
                              height: 80,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: SranKText(
                                      TxtName: user.name,
                                      Txtsize: 16,
                                      Txtfontweight: FontWeight.w600,
                                    ),
                                  ),
                                  if (interactions.isNotEmpty)
                                    Row(
                                      children: interactions
                                          .map(
                                            (interaction) => Padding(
                                          padding:
                                          const EdgeInsets.only(left: 5),
                                          child:
                                          interactionIcon(interaction),
                                        ),
                                      )
                                          .toList(),
                                    ),
                                ],
                              ),

                              SranKText(
                                TxtName:
                                user.address ?? user.signupAddress,
                                Txtsize: 12,
                                TxtColor: Colors.grey,
                              ),

                              const SizedBox(height: 6),

                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    buildContactOption(
                                      icon: Icons.email,
                                      label: 'email'.tr,
                                      color: Colors.blue,
                                      onTap: () =>
                                          UrlHelper.email(
                                              context, user.email),
                                    ),
                                    buildContactOption(
                                      icon: Icons.call,
                                      label: 'call'.tr,
                                      color: Colors.green,
                                      onTap: () =>
                                          UrlHelper.call(
                                              context, user.mobile),
                                    ),
                                    buildContactOption(
                                      iconData:
                                      FontAwesomeIcons.message.data,
                                      label: 'chats'.tr,
                                      color: Colors.orange,
                                      onTap: () {
                                        Get.toNamed('/chat', arguments: {
                                          "/chatData": MessageModel(
                                            senderId:
                                            UserRepository.getSUID(),
                                            businessId: business.id,
                                            businessName:
                                            business.businessName,
                                            receiverId:
                                            user.srankId,
                                          )
                                        });
                                      },
                                    ),
                                    buildContactOption(
                                      iconData:
                                      FontAwesomeIcons.whatsapp.data,
                                      label: 'whatsapp'.tr,
                                      color: Colors.teal,
                                      onTap: () =>
                                          UrlHelper.whatsapp(
                                            context,
                                            user.mobile,
                                            message:
                                            "auto_reply_message".trParams({
                                              "userName": user.name,
                                              "businessName":
                                              business.businessName.toString(),
                                            }),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const CustomDivider(),
                  ],
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget buildContactOption({
    IconData? icon,
    IconData? iconData,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon != null
                  ? Icon(icon, color: color, size: 19)
                  : Icon(iconData!, color: color, size: 19),
              const SizedBox(width: 4),
              Flexible(
                // टेक्स्ट को उपलब्ध जगह में समेटें
                child: SranKText(
                  TxtColor: color,
                  Txtsize: 9,
                  TxtName: label,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget interactionIcon(String interaction) {
    switch (interaction) {
      case "Called":
        return SrankIcon(
          icon: FontAwesomeIcons.phone.data,
          iconSize: 14,
          color: CustomColor.hometopBars,
        );
      case "Clicked":
        return SrankIcon(
          icon: FontAwesomeIcons.eye.data,
          iconSize: 14,
          color: CustomColor.hometopBars,
        );
      case "Enquired":
        return SrankIcon(
          icon: FontAwesomeIcons.commentDots.data,
          iconSize: 14,
          color: CustomColor.hometopBars,
        );
      default:
        return SrankIcon(
          icon: FontAwesomeIcons.infoCircle.data,
          iconSize: 14,
          color: CustomColor.hometopBars,
        );
    }
  }

// Helper function to assign colors to different interaction types
  Color interactionColor(String interaction) {
    switch (interaction) {
      case "Called":
        return Colors.blue;
      case "Clicked":
        return Colors.orange;
      case "Enquired":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget sectionHeader({
    bool button = true,
    required String title,
    required VoidCallback onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SranKText(
                TxtName: title,
                Txtsize: 16,
                Txtfontweight: FontWeight.bold,
              ),
              if (button)
                buildEditButton().onTap(() {
                  onEdit();
                })
            ],
          ),
          SizedBox(
            height: 10,
          )
        ],
      ),
    );
  }

  Widget _titleValue(
      String title,
      String? value, {
        Color? valueColor,
      }) {
    if (value == null || value.trim().isEmpty || value.toLowerCase() == 'na') {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: SranKText(
              Txtsize: 13,
              TxtName: "$title : ",
              type: SranKTextType.heading,
            ),
          ),
          Expanded(
            flex: 4,
            child: SranKText(
              TxtName: value,
              type: SranKTextType.about,
              Txtsize: 14,
              TxtColor: valueColor ?? Colors.black87, // 👈 optional color
            ),
          ),
        ],
      ),
    );
  }


  Widget _titleValue1(String title, String? value,{
    String?  data , // 👈 optional + default false
    VoidCallback? onVerifiedTap,
    VoidCallback? onNotVerifiedTap,
  }) {
    if (value == null || value.trim().isEmpty || value.toLowerCase() == 'na') {
      return const SizedBox();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: SranKText(
              Txtsize: 13,
              TxtName: "$title : ",
              type: SranKTextType.heading,
            ),
          ),
          Expanded(
            flex: 3,
            child: SranKText(
              TxtName: value,
              type: SranKTextType.about,
              Txtsize: 14,
              TxtColor: Colors.black87,
            ),
          ),
          if (data != null)
            IconButton(
              icon: Icon(
                size: 20,
                data == '0' ? Icons.warning : Icons.verified,
                color: data == '0' ? Colors.orange : Colors.green,
              ),
              onPressed: () {
                if (data == '0') {
                  onNotVerifiedTap?.call();
                } else {
                  onVerifiedTap?.call();
                }
              },
            ),    ],
      ),
    );
  }

  Widget buildBusinessHours(Map<String, String> hours) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...hours.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(entry.key, style: TextStyle(fontSize: 14)),
                Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: 14,
                    color: entry.value.toLowerCase() == 'closed'
                        ? Colors.red
                        : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget businessTimingWidget(BusinessTiming? timing) {
    if (timing == null) {
      return const SranKText(TxtName: "No timing data available");
    }

    final isCustomTime = timing.customTime?.trim() == "1";

    final week = [
      {
        'label': 'monday'.tr,
        'status': timing.monStatus,
        'open': timing.monOpen,
        'close': timing.monClose,
      },
      {
        'label': 'tuesday'.tr,
        'status': timing.tueStatus,
        'open': timing.tueOpen,
        'close': timing.tueClose,
      },
      {
        'label': 'wednesday'.tr,
        'status': timing.wedStatus,
        'open': timing.wedOpen,
        'close': timing.wedClose,
      },
      {
        'label': 'thursday'.tr,
        'status': timing.thurStatus,
        'open': timing.thurOpen,
        'close': timing.thurClose,
      },
      {
        'label': 'friday'.tr,
        'status': timing.friStatus,
        'open': timing.friOpen,
        'close': timing.friClose,
      },
      {
        'label': 'saturday'.tr,
        'status': timing.satStatus,
        'open': timing.satOpen,
        'close': timing.satClose,
      },
      {
        'label': 'sunday'.tr,
        'status': timing.sunStatus,
        'open': timing.sunOpen,
        'close': timing.sunClose,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...week.map((day) {
          final label = day['label'] ?? 'Unknown';
          final status = (day['status'] ?? '').toString().toLowerCase().trim();
          final open = (day['open'] ?? '').toString().trim();
          final close = (day['close'] ?? '').toString().trim();
          final isOpen = status == 'open';

          String display;
          if (isCustomTime) {
            display = isOpen ? 'open' : 'closed';
          } else {
            display = isOpen && open.isNotEmpty && close.isNotEmpty
                ? '$open - $close'
                : 'closed';
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  TxtName: label,
                  type: SranKTextType.heading,
                  Txtsize: 16,
                ),

                /// Right Side
                Row(
                  children: [
                    if (display.toLowerCase() == "closed") ...[
                      const Icon(
                        Icons.cancel,
                        color: Colors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                    ],

                    SranKText(
                      TxtName: display.tr,
                      type: SranKTextType.about,
                      Txtsize: 16,
                      TxtColor: display.toLowerCase() == "closed"
                          ? Colors.red
                          : Colors.black87,
                    ),
                  ],
                ),
              ],
            ),
          );

        }),
      ],
    );
  }

  Widget _servicesShow(List<BusinessService> businessServ) {
    if (businessServ.isEmpty) {
      return Center(
        child: SranKText(
          TxtName: 'no_services_available'.tr,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: businessServ.length,
      itemBuilder: (context, index) {
        final service = businessServ[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SranKText(
                TxtName: service.serviceName,
                Txtsize: 18,
                Txtfontweight: FontWeight.bold,
                TxtColor: Colors.black87,
              ),
              const SizedBox(height: 6),
              SranKText(
                TxtName: "price_label".trParams({
                  "price": service.servicePrice.toString(),
                }),
                Txtsize: 16,
                TxtColor: Colors.green,
                Txtfontweight: FontWeight.w600,
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) {
        return const Divider(
          color: Colors.grey,
          height: 1,
          thickness: 0.5,
        );
      },
    );
  }

  Widget _productsShow(List<BusinessProduct> products) {
    if (products.isEmpty) {
      return Center(
        child: SranKText(
          TxtName: 'no_products_available'.tr,
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length, // last divider ke liye +1
      itemBuilder: (context, index) {
        final product = products[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green),
                    image: DecorationImage(
                      image: getImageProviderFromString(
                        product.productImage,
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: (product.productImage == null && product.productImage.isEmpty)
                      ? const Icon(Icons.add_a_photo, color: Colors.green, size: 30)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SranKText(
                      TxtName: product.productName,
                      Txtsize: 16,
                      Txtfontweight: FontWeight.w600,
                    ),
                    const SizedBox(height: 4),
                    SranKText(
                      TxtName: product.productDesc,
                      Txtsize: 14,
                      TxtColor: Colors.grey,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        SranKText(
                          TxtName:
                              "₹${product.productDiscountPrice.toStringAsFixed(2)}",
                          Txtsize: 16,
                          Txtfontweight: FontWeight.bold,
                          TxtColor: Colors.green,
                        ),
                        const SizedBox(width: 8),
                        if (product.productMrp !=
                            product.productDiscountPrice.toString())
                          SranKText(
                            TxtName: "₹${product.productMrp}",
                            Txtsize: 14,
                            TxtColor: Colors.grey,
                            TxtfontStyle: FontStyle.italic,
                          ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: SranKText(
                            TxtName: "${product.productDiscount}% off",
                            Txtsize: 14,
                            Txtfontweight: FontWeight.w500,
                            TxtColor: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SranKText(
                      TxtName: "qty_label".trParams({
                        "qty": product.productQuantity.toString(),
                      }),
                      Txtsize: 13,
                      TxtColor: Colors.grey,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) {
        return const Divider(
          color: Colors.grey,
          height: 1,
          thickness: 0.5,
        );
      },
    );
  }

  Widget _goMap() {
    double selectedLat = double.tryParse(business.gpsLatitude ?? '') ?? 0.0;
    double selectedLng = double.tryParse(business.gpsLongitude ?? '') ?? 0.0;

    return SizedBox(
      height: 500,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SelectLocationMap(
                initialLat: selectedLat.toString(),
                initialLng: selectedLng.toString(),
                onLocationSelected: (latLng) async {
                  selectedLat = latLng.latitude;
                  selectedLng = latLng.longitude;
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          SrankButton1(
            text: 'update_business_location'.tr,
            onPressed: () async {
              debugPrint('Final Location: $selectedLat, $selectedLng');
              Map<String, String> businessData = {
                "gpslatitude": "$selectedLat",
                "gpslongitude": "$selectedLng",
                // "businessName": provider.businessNameController.text,
                // "isSelectCategoryId":
                // isSelectedCategory.map((e) => e.id.toString()).join(','),
                // "isSelectCategoryName":
                // isSelectedCategory.map((e) => e.categoryName).join(','),
                // "isSelectSubCategoryId":
                // isSelectSubCategory.map((e) => e.id).join(','),
                // "isSelectSubCategoryName":
                // isSelectSubCategory.map((e) => e.categoryName).join(','),
                // "businessType":
                // Provider.of<AddBusinessCategory>(context, listen: false)
                //     .businessType,
                // "personName": provider.personNameController.text,
                // "phone": provider.businessPhoneController.text,
                // "whatApps": provider.businesswhatAppController.text,
                // "email": provider.businessEmailController.text,
                // "address": provider.houseNoController.text,
                // "area": provider.roadNameController.text,
                // "city": provider.cityController.text,
                // "state": provider.stateController.text,
                // "pinCode": provider.pincodeController.text,
                // "tagLine": provider.tagLineController.text,
                // "description": provider.descController.text,
                // "establish": provider.estdController.text,
                // "payments": formatModes(pay)
              };
              final userProvider =
                  Provider.of<UserProvider>(context, listen: false);
              await SrankBazaar.addBusinessList(
                context.read<UpdateFlowProvider>(),
                business.businessId!,
                businessData,
                Provider.of<AddressProvider>(context, listen: false),
                userProvider.user!,
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
