import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'package:srankbazaar/CustomWidget/SrankButton.dart';
import 'package:srankbazaar/Model/Dynamic/BusinessImage.dart';
import 'package:srankbazaar/bittudev.dart';
import '../../Chat/Model/chatModel.dart';
import '../../CustomFunction.dart';
import '../../CustomHelperClass/UrlHelper.dart';
import '../../CustomWidget/BottomSheets.dart';
// ignore: unused_import
import '../../CustomWidget/CustomDivider.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../../Model/Dynamic/BusinessProfile.dart';
import '../../CustomWidget/SrankText.dart';
import '../../RenderWidget/ActionButtonGrid.dart';
import '../../RenderWidget/RatingBar.dart';
import '../../SrankBazaar.dart';
import '../../StateManagement/AdressProvider.dart';
import '../../StateManagement/CustomProvider.dart';
import '../../StateManagement/CustomScrollProvider.dart';
import '../../StateManagement/UpdateFlowChartProvider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ShowBusinessDetails extends StatefulWidget {
  const ShowBusinessDetails({super.key});

  @override
  State<ShowBusinessDetails> createState() => _ShowBusinessDetailsState();
}

class _ShowBusinessDetailsState extends State<ShowBusinessDetails> {
  late BusinessProfile businessProfile;
  late List<BusinessImage> businessImage;
  late List<BusinessService> businessService;
  late List<BusinessProduct> businessProduct;

  late ScrollStateProvider scrollProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Map arguments = Get.arguments ?? {};
    businessProfile = arguments['/businessProfile'];
    businessImage = arguments['/businessImage'];
    businessService = arguments['/businessViewService'];
    businessProduct = arguments['/businessProduct'];
    scrollProvider = Provider.of<ScrollStateProvider>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: scrollProvider.scrollController,
        slivers: <Widget>[
          SliverAppBar(
            backgroundColor: Colors.green,
            expandedHeight: 230,
            pinned: true,
            centerTitle: true, // ✅ This centers the title
            flexibleSpace: FlexibleSpaceBar(
              title: scrollProvider.showTitle
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          capitalizeFirstLetter(
                              str: businessProfile.businessName ?? "Business"),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : Container(),
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              background: _bannerTopShow(context, businessImage),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade300),
              ),
              padding: const EdgeInsets.all(12),
              child: _buildInputStep(context, businessProfile, businessImage,
                  businessService, businessProduct),
            ),
          )
        ],
      ),
    );
  }
}

Widget _buildInputStep(
    BuildContext context,
    BusinessProfile businessProfile,
    List<BusinessImage> images,
    List<BusinessService> businessService,
    List<BusinessProduct> businessProduct) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SranKText(
        textlength: 60,
        Txtsize: 20,
        TxtColor: Colors.black,
        TxtName: capitalizeFirstLetter(
            str: businessProfile.businessName ?? "Business"),
      ),
      SizedBox(height: 10),
      Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.green, // Border color
            width: 1.0, // Border width
          ),
          borderRadius: BorderRadius.circular(10.0), // Rounded corners
        ),
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start, // Align text to the start
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  Txtsize: 14,
                  Txtfontweight: FontWeight.w400,
                  TxtName:
                      "${'weAre'.tr} ${capitalizeFirstLetter(str: businessProfile.businessType ?? 'Business')}",
                ),
                SranKText(
                  TxtColor: Colors.black,
                  Txtsize: 13,
                  Txtfontweight: FontWeight.w400,
                  TxtName:
                      "${'since'.tr} ${capitalizeFirstLetter(str: businessProfile.yearOfEstablished ?? 'Business')}",
                ),
              ],
            ),
            SizedBox(height: 6), // Space between type and next row
            SranKText(
              textlength: 100000,
              TxtColor: Colors.black,
              Txtsize: 13,
              Txtfontweight: FontWeight.w400,
              TxtName:
                  "${'#😎'.tr} ${capitalizeFirstLetter(str: businessProfile.tagLine ?? 'Business')}",
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      SranKText(TxtName: 'actions'.tr),
      const SizedBox(height: 10),
      _button(context, businessProfile),
      const SizedBox(height: 10),
      SranKText(TxtName: 'rateUs'.tr),
      const SizedBox(height: 10),
      RatingWidgetBar(
        businessId: '${businessProfile.businessId}',
      ),
      const SizedBox(height: 20),
      _swipable(
          context, businessProfile, images, businessService, businessProduct),
    ],
  );
}

Widget _bannerTopShow(BuildContext context, List<BusinessImage> businessImage) {
  if (businessImage.isEmpty) {
    return const Center(child: PlatformProgress());
  }
  List<String> imageLinks = businessImage
      .map((img) => img.businessImage) // assuming businessImage is a String
      .toList();
  return bannerBusinessShow(imageLinks);
}

Widget _swipable(
  BuildContext context,
  BusinessProfile profile,
  List<BusinessImage> images,
  List<BusinessService> businessService,
  List<BusinessProduct> businessProduct,
) {
  List<String> headings = [
    'About',
    'Photos',
    'Services',
    'Products',
    'Reviews'
  ];

  return Consumer<TabProvider>(
    builder: (context, tabProvider, child) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(headings.length, (index) {
                bool isSelected = tabProvider.selectedTabIndex == index;
                return GestureDetector(
                  onTap: () {
                    tabProvider.setTabIndex(index);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.green
                          : Colors.green.withOpacity(0.1),
                      borderRadius: index == 0
                          ? const BorderRadius.horizontal(
                              left: Radius.elliptical(12, 12))
                          : index == headings.length - 1
                              ? const BorderRadius.horizontal(
                                  right: Radius.elliptical(12, 12))
                              : BorderRadius.zero,
                    ),
                    child: Text(
                      headings[index],
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? Colors.white : Colors.green[900],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: MediaQuery.of(context).size.height *
                0.6, // OR use `Expanded` if you want to fill
            child: PageView(
              controller: tabProvider.pageController,
              onPageChanged: (index) => tabProvider.updateFromSwipe(index),
              children: [
                SingleChildScrollView(child: _About(context, profile)),
                SingleChildScrollView(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SranKText(
                      TxtName: 'photos'.tr,
                      Txtsize: 18,
                      Txtfontweight: FontWeight.bold,
                    ),
                    businessphotoShow(context, images),
                  ],
                )),
                SingleChildScrollView(
                    child: _services(context, profile, businessService)),
                SingleChildScrollView(
                    child: _product(context, profile, businessProduct)),
                SingleChildScrollView(child: review(context)),
              ],
            ),
          ),
        ],
      );
    },
  );
}

Widget _button(BuildContext context, BusinessProfile profile) {
  return Container(child: ActionButtonsGrid(
    onPresses: (String path) {
      handleButtonTap(context, path, profile);
    },
  ));
}

_About(BuildContext context, BusinessProfile profile) {
  double size = 14;
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SranKText(TxtName: 'about'.tr),
        const SizedBox(height: 10),
        SranKText(
          TxtName: 'contactPerson'.tr,
          Txtsize: size,
          Txtfontweight: FontWeight.bold,
        ),
        SizedBox(
          height: 5,
        ),
        SranKText(
          TxtName:
              '${capitalizeFirstLetter(str: profile.contactPersonName!)}'.tr,
          TxtColor: Colors.black,
          Txtsize: 14,
          Txtfontweight: FontWeight.normal,
        ),
        const SizedBox(height: 16),
        SranKText(
          TxtName: 'businessAddress'.tr,
          Txtsize: size,
          Txtfontweight: FontWeight.bold,
        ),
        SizedBox(
          height: 5,
        ),
        SranKText(
          TxtName: '${profile.fullAddress}, ${profile.pincode}'.tr,
          TxtColor: Colors.black,
          Txtsize: 14,
          Txtfontweight: FontWeight.normal,
          textlength: 65,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.delivery_dining, color: Colors.green, size: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.yellow[700],
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('FREE',
                  style: TextStyle(fontSize: 10, color: Colors.white)),
            ),
            Text('${profile.logistryRange ?? "0"} Km Delivery'),
          ],
        ),
        const SizedBox(height: 16),
        SranKText(
          TxtName: 'businessHours'.tr,
          Txtsize: size,
          Txtfontweight: FontWeight.bold,
        ),
        const SizedBox(height: 10),
        Consumer<CustomProvider>(
          builder: (context, provider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // View More / View Less Text & Arrow Icon
                Container(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Day label
                          SizedBox(
                            width:
                                45, // Adjust width to create space for the day
                            child: Text(
                              "${Provider.of<AddressProvider>(context, listen: false).formattedDate}   ",
                              style:
                                  TextStyle(fontSize: 13, color: Colors.black),
                            ),
                          ),
                          // Status icon (Open/Close)
                          SizedBox(
                            width: 60, // Adjust space for the icon
                            child: Text(
                              '${businessListOpenClose(profile, context) == "Open" ? "🟢Open   " : "🔴Close   "} ',
                              style:
                                  TextStyle(fontSize: 13, color: Colors.black),
                            ),
                          ),
                          // Time range or "24 Hours"
                          Text(
                            getTodayTimeRange(profile),
                            style: TextStyle(fontSize: 13, color: Colors.black),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          provider.showDateFun();
                        },
                        child: Text(
                          provider.showDate ? "viewLess".tr : "viewMore".tr,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.green,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                if (provider.showDate) showWeekOfDay(context, profile)
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        profile.modePayment!.isNotEmpty
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SranKText(
                    TxtName: 'modeOfPayment'.tr,
                    Txtsize: size,
                    Txtfontweight: FontWeight.bold,
                  ),
                  const SizedBox(height: 10),
                  Consumer<CustomProvider>(
                    builder: (context, provider, child) {
                      List<String> paymentModes = [];
                      if (profile.modePayment != null &&
                          profile.modePayment!.isNotEmpty) {
                        paymentModes = profile.modePayment!
                            .split(',')
                            .map((e) => e.trim())
                            .toList();
                        if (paymentModes.contains("COD")) {
                          paymentModes.remove("COD");
                          paymentModes.insert(0, "COD (Cash On Delivery)");
                        }
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check,
                                        size: 16, color: Colors.green),
                                    const SizedBox(width: 6),
                                    SranKText(
                                      TxtName: '${paymentModes[0]}',
                                      Txtsize: 14,
                                      TxtColor: Colors.black,
                                      Txtfontweight: FontWeight.w500,
                                    ),
                                  ],
                                ),
                              ),
                              // SranKText(TxtName: ''.tr,TxtColor: Colors.black,Txtsize: 14,Txtfontweight: FontWeight.w500,textlength: 80,),
                              GestureDetector(
                                onTap: () {
                                  provider.showPaymetModeFun();
                                },
                                child: paymentModes.length > 1
                                    ? Text(
                                        provider.showPaymetMode
                                            ? "viewLess".tr
                                            : "viewMore".tr,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.green,
                                        ),
                                      )
                                    : Container(),
                              ),
                            ],
                          ),
                          if (provider.showPaymetMode)
                            paymentModes.length > 1
                                ? showPaymentMethod(context, paymentModes)
                                : Container()
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              )
            : Container(),
        SranKText(
          TxtName: 'yearOfBusinessEstablished'.tr,
          Txtsize: size,
          Txtfontweight: FontWeight.bold,
          textlength: 80,
        ),
        SranKText(
          TxtName: '${profile.yearOfEstablished}'.tr,
          TxtColor: Colors.black,
          Txtsize: 14,
          Txtfontweight: FontWeight.w500,
          textlength: 80,
        ),
        const SizedBox(height: 16),
        SranKText(
          TxtName: 'socialMediaLink'.tr,
          Txtsize: size,
          Txtfontweight: FontWeight.bold,
        ),
        Row(
          children: [
            IconButton(
                icon: const FaIcon(FontAwesomeIcons.facebook),
                color: Colors.blue,
                iconSize: 30,
                onPressed: () {
                  launchExternalUrl(profile.facebookLink!);
                }),
            IconButton(
                icon: const FaIcon(FontAwesomeIcons.whatsapp),
                color: Colors.green,
                iconSize: 30,
                onPressed: () {
                  UrlHelper.whatsapp(context, profile.whatsappNumber!);
                }),
            IconButton(
                icon: const FaIcon(FontAwesomeIcons.linkedinIn),
                color: Colors.blue,
                iconSize: 30,
                onPressed: () {
                  launchExternalUrl(profile.linkedinLink!);
                }),
            IconButton(
                icon: const FaIcon(FontAwesomeIcons.instagram),
                color: Colors.red,
                iconSize: 30,
                onPressed: () {
                  launchExternalUrl(profile.instagramLink!);
                }),
            IconButton(
                icon: const FaIcon(FontAwesomeIcons.twitter),
                color: Colors.blue,
                iconSize: 30,
                onPressed: () {
                  launchExternalUrl(profile.twitterLink!);
                }),
          ],
        ),
      ],
    ),
  );
}

Widget _services(BuildContext context, BusinessProfile businessProfile,
    List<BusinessService> businessService) {
  if (businessService.isEmpty) {
    return SranKText(TxtName: 'No services available');
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SranKText(TxtName: 'services'.tr),
      ListView.separated(
        padding: EdgeInsets.only(top: 8),
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: businessService.length,
        separatorBuilder: (_, __) =>
            SizedBox(height: 8), // Small gap between service cards
        itemBuilder: (context, index) {
          final service = businessService[index];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(2, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SranKText(TxtName: 'Name: ', Txtsize: 15),
                    SranKText(
                      TxtName: service.serviceName,
                      Txtsize: 16,
                      textlength: 30,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SranKText(TxtName: 'Fee: ₹', Txtsize: 15),
                    SranKText(TxtName: service.servicePrice, Txtsize: 16),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  // width: 100,
                  child: SrankButton(
                      text: "chat".tr,
                      onPressed: () {
                        print(businessProfile.userId);
                        print(businessProfile.id);
                        print(businessProfile.businessName);

                        Get.toNamed('/chat', arguments: {
                          "/chatData": MessageModel(
                            senderId: UserRepository.getSUID(),
                            businessId: businessProfile.id,
                            businessName: businessProfile.businessName,
                            receiverId: businessProfile.userId,
                          )
                        });
                      }),
                ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

Widget _product(BuildContext context, BusinessProfile businessProfile,
    List<BusinessProduct> businessProduct) {
  if (businessProduct.isEmpty) {
    return SranKText(TxtName: 'No products available');
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SranKText(TxtName: 'Products'),
      GridView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: businessProduct.length,
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // Two columns
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.75,
        ),
        itemBuilder: (context, index) {
          final product = businessProduct[index];
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12)),
                      child: CachedImage(
                        imageUrl: product.productImage,
                        height: 100,
                        width: double.infinity,
                      ),
                    ),
                    // Discount badge
                    if (product.productDiscount.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${product.productDiscount}${'%'}',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                  ],
                ),
                // Product Info
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.productName,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text("MRP: ₹${product.productMrp}",
                          style: TextStyle(
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough)),
                      Text("Price: ₹${product.productDiscountPrice}",
                          style: TextStyle(fontSize: 14, color: Colors.green)),
                      SizedBox(
                        height: 5,
                      ),
                      SizedBox(
                          height: 30,
                          child: SrankButton(
                              text: "chat".tr,
                              onPressed: () {
                                Get.toNamed('/chat', arguments: {
                                  "/chatData": MessageModel(
                                    senderId: UserRepository.getSUID(),
                                    businessId: businessProfile.id,
                                    businessName: businessProfile.businessName,
                                    receiverId: businessProfile.userId,
                                  )
                                });
                              }))
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

Widget review(BuildContext context) {
  final reviewState = Provider.of<ScrollStateProvider>(context);
  final RatingCounts businessRating = reviewState.reviewCount;
  final int total = businessRating.total;
  final List<ReviewModel> reviewModelMess = reviewState.reviewModelMess;

  final int visibleCount = reviewState.showAllReviews
      ? reviewModelMess.length
      : (reviewModelMess.length > 3 ? 3 : reviewModelMess.length);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SranKText(TxtName: 'Reviews'.tr, Txtsize: 18),
      const SizedBox(height: 10),

      ...List.generate(6, (index) {
        final star = 5 - index;
        final count = _getRatingCount(star, businessRating);
        final double percentage = total > 0 ? count / total : 0;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            children: [
              const Icon(Icons.star, size: 20, color: Colors.amber),
              const SizedBox(width: 8),
              SranKText(TxtName: '$star ★', Txtsize: 14),
              const SizedBox(width: 10),
              Expanded(
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.green.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green),
                ),
                child: SranKText(
                  TxtName: '$count',
                  Txtsize: 12,
                  type: SranKTextType.about,
                  TxtColor: Colors.black87,
                ),
              ),
            ],
          ),
        );
      }),

      const SizedBox(height: 20),

      // 📝 Review list
      if (reviewModelMess.isEmpty)
        const Center(child: SranKText(TxtName: "No reviews yet"))
      else
        Column(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(8),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleCount,
              itemBuilder: (context, index) {
                final review = reviewModelMess[index];
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Username and date
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SranKText(
                            TxtName: review.username,
                            Txtsize: 14,
                            TxtColor: Colors.black87,
                          ),
                          SranKText(
                            TxtName: DateFormat('dd MMM yyyy')
                                .format(review.createdAt),
                            type: SranKTextType.about,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Rating stars
                      RatingBarIndicator(
                        rating: review.rating,
                        itemBuilder: (context, _) =>
                            const Icon(Icons.star, color: Colors.amber),
                        itemCount: 5,
                        itemSize: 20.0,
                        direction: Axis.horizontal,
                      ),

                      const SizedBox(height: 8),

                      // Review text
                      if (review.review.isNotEmpty)
                        SranKText(
                          TxtName: review.review,
                          Txtsize: 13,
                          TxtColor: Colors.black87,
                          type: SranKTextType.about,
                        ),

                      // Business owner reply
                      if (review.businessOwnerReply.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.reply,
                                  size: 16, color: Colors.green),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  review.businessOwnerReply,
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

            // 🌿 View More / View Less button
            if (reviewModelMess.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Center(
                  child: GestureDetector(
                    onTap: () => reviewState.toggleShowAll(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SranKText(
                            TxtName: reviewState.showAllReviews
                                ? "View Less"
                                : "View More",
                            Txtsize: 12,
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            reviewState.showAllReviews
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
    ],
  );
}

int _getRatingCount(int star, RatingCounts ratings) {
  switch (star) {
    case 5:
      return ratings.five;
    case 4:
      return ratings.four;
    case 3:
      return ratings.three;
    case 2:
      return ratings.two;
    case 1:
      return ratings.one;
    case 0:
      return ratings.zero;
    default:
      return 0;
  }
}

void handleButtonTap(
    BuildContext context, String path, BusinessProfile profile) {
  switch (path) {
    case '/callnow':
      SrankBazaar.championUpdate(
          businessId: profile.businessId!,
          clickedSrankId: UserRepository.getSUID());
      UrlHelper.call(context, profile.mobileNumber!);
      break;
    case '/enquiry':
      onSheetShowContents(context, enquiryBusiness(context, profile));
      break;
    case '/website':
      UrlHelper.openUrl(context, profile.website!);
      break;
    case '/whatApp':
      UrlHelper.whatsapp(context, profile.whatsappNumber!);
      break;
    case '/navigate':
      UrlHelper.mapWithLatLong(
          context, profile.gpsLatitude!, profile.gpsLongitude!);
      break;
    case '/download':
      if (profile.brochure!.isNotEmpty) {
        downloadAndOpenPdf("${profile.brochure}");
      } else {
        Get.snackbar(
          'Brochure Unavailable',
          'Currently, no brochure is available for this business.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      }

      break;
    case '/business-card':
      Get.toNamed('/businessCardScreen', arguments: {'businessCard': profile});
      break;
    case '/share':
      shareBusinessInfo(profile);
      break;
    default:
      print('Unknown action path: $path');
  }
}

class FullScreenImageViewer extends StatefulWidget {
  final List<BusinessImage> images;
  final int initialIndex;

  const FullScreenImageViewer({
    Key? key,
    required this.images,
    required this.initialIndex,
  }) : super(key: key);

  @override
  _FullScreenImageViewerState createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Image Preview'),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        itemBuilder: (context, index) {
          final image = widget.images[index].businessImage;
          return InteractiveViewer(
            child: Center(
              child: checkUrlFormat(image)
                  ? CachedImage(imageUrl: image)
                  : Image.asset(image),
            ),
          );
        },
      ),
    );
  }
}
