// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:lottie/lottie.dart';
// import 'package:provider/provider.dart';
// import 'package:srankbazaar/CustomWidget/SrankText.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../Constant/ConstList.dart';
// import '../Constant/ConstantColor.dart';
// import '../CustomFunction.dart';
// import '../CustomWidget/AlertDialog.dart';
// import '../CustomWidget/SrankIconsButton.dart';
// import '../Database/DBHelper.dart';
// import '../Model/Dynamic/Category.dart';
// import '../RenderWidget/CustomRender.dart';
// import '../RenderWidget/MarqueeWidget.dart';
// import '../Skleton/BannerSkleton.dart';
// import '../StateManagement/AccountProvider.dart';
// import '../StateManagement/AdressProvider.dart';
// import '../StateManagement/BusinessSubCategory.dart';
// import '../StateManagement/RecomendedServices.dart';
// import '../test.dart';
//
// class RecoverHome extends StatefulWidget {
//   const RecoverHome({super.key});
//
//   @override
//   _HomeState createState() => _HomeState();
// }
//
// class _HomeState extends State<RecoverHome> {
//   DBHelper? dbRef;
//   @override
//   void initState() {
//     super.initState();
//     dbRef = DBHelper.getInstance;
//     Future.microtask(() {
//       WidgetsBinding.instance.addPostFrameCallback((_) async {
//         await Provider.of<UserProvider>(context, listen: false).fetchCategory();
//         await Provider.of<SubCategory>(context, listen: false).fetchCategory();
//         await Provider.of<UserProvider>(context, listen: false)
//             .fetchProfessionalSkills();
//         await Provider.of<UserProvider>(context, listen: false)
//             .fetchCategoryWise();
//         await Provider.of<UserProvider>(context, listen: false).fetchUserData();
//       });
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: CustomColor.primaryColor,
//       body: SingleChildScrollView(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             _header(context),
//             _searchBar(context),
//             const SizedBox(
//               height: 10,
//             ),
//             _bannerTopShow(context),
//             freeList(context),
//             _category(context),
//
//             _imageBanner(
//                 context: context,
//                 txtName: 'listYourBusiness'.tr,
//                 imagePath: "assets/images/logo/list-your-business.jpg",
//                 calBack: () async {
//                   showConfirmationDialog(
//                     title: 'businessLocationConfirmation'.tr,
//                     message: 'areYouBusinessLocation'.tr,
//                     confirmButtonText: 'Okay',
//                     onConfirm: () {
//                       Navigator.of(context).pop();
//                     Get.toNamed('/addBusinessDetails');
//                     },
//                     onCancel: (){
//                       Navigator.of(context).pop();
//                       showDialogBox(context: context, title: 'businessLocationConfirmation'.tr, message: 'pleaseMoveYouFreeBusinessListing'.tr);
//                     },
//                     context: context,
//                   );
//                 }),
//             const SizedBox(
//               height: 10,
//             ),
//             _homeServices(context),
//             const SizedBox(
//               height: 10,
//             ),
//             _imageBanner(
//                 context: context,
//                 txtName: 'uploadYourAdSet'.tr,
//                 imagePath: "assets/images/logo/advertise-banner.jpg",
//                 calBack: () {}),
//             const SizedBox(
//               height: 10,
//             ),
//             _imageBanner(
//                 context: context,
//                 txtName: 'businessSupport'.tr,
//                 imagePath: "assets/images/logo/grow-business-support.jpg",
//                 calBack: () {
//                   var list =
//                   Provider.of<SubCategory>(context, listen: false)
//                       .subCategoryFilterFun('188');
//                   print(list[0].title);
//                   // if (list.isNotEmpty) {
//                   //   Get.toNamed('/subViewAll', arguments: {
//                   //     'category': list, // Assuming category is a list of Category objects
//                   //     'data': recomended[index], // Your string message
//                   //   });
//                   // } else {
//                   //   Get.toNamed('/servicesPage', arguments: {
//                   //     'category': recomended[index],
//                   //   });
//                   // }
//                 }),
//             const SizedBox(
//               height: 10,
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SizedBox(
//                   width: 180,
//                   child: _imageBanner(
//                       context: context,
//                       txtName: 'appWebDevelop'.tr,
//                       imagePath: "assets/images/logo/website-app-dev.jpg",
//                       calBack: () {}),
//                 ),
//                 SizedBox(width: 10,),
//                 SizedBox(
//                   width: 180,
//                   child: _imageBanner(
//                       context: context,
//                       txtName: 'digitalMarketing'.tr,
//                       imagePath:
//                           "assets/images/logo/digital-marketing-services.jpg",
//                       calBack: () {}),
//                 ),
//               ],
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             SranKText(
//               TxtName: "businessEvent".tr,
//               Txtfontweight: FontWeight.bold,
//               Txtsize: 25,
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             _imageBanner(
//                 context: context,
//                 txtName: 'digitalPoster'.tr,
//                 imagePath: "assets/images/logo/edit-digital-poster.jpg",
//                 calBack: () {}),
//             const SizedBox(
//               height: 10,
//             ),
//             _popular(context),
//             const SizedBox(
//               height: 10,
//             ),
//             _imageBanner(
//                 context: context,
//                 txtName: 'talkAppointment'.tr,
//                 imagePath: "assets/images/logo/docters.jpg",
//                 calBack: () {}),
//             _recomended(context),
//             const SizedBox(
//               height: 10,
//             ),
//             SranKText(
//               TxtName: "middleAdSet".tr,
//               Txtfontweight: FontWeight.bold,
//               Txtsize: 20,
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             _bannerMiddleShow(context),
//             const SizedBox(
//               height: 10,
//             ),
//             _rentHire(context),
//             const SizedBox(
//               height: 10,
//             ),
//             _imageBanner(
//                 context: context,
//                 txtName: 'realEstate'.tr,
//                 imagePath: "assets/images/logo/dream-house.jpg",
//                 calBack: () {}),
//             const SizedBox(
//               height: 10,
//             ),
//             _imageBanner(
//                 context: context,
//                 txtName: 'humanResource'.tr,
//                 imagePath: "assets/images/logo/HRMS Image.jpg",
//                 calBack: () {}),
//             const SizedBox(
//               height: 10,
//             ),
//             SranKText(
//               TxtName: "popularBrands".tr,
//               Txtfontweight: FontWeight.bold,
//               Txtsize: 20,
//             ),
//             const SizedBox(
//               height: 5,
//             ),
//             _bannerBottomShow(
//               context,
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             _videoPlayer(context),
//             const SizedBox(
//               height: 10,
//             ),
//             _goToSite(context),
//             const SizedBox(
//               height: 10,
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           // Action to perform when button is pressed
//           print('Floating button pressed!');
//         },
//         child: Image.network(
//           'https://srankbazaar.com/images/Support_Icon-removebg-preview.webp',
//         ), // Custom image as the child
//         backgroundColor:
//             Colors.transparent, // Set background color to transparent
//         elevation: 0, // Optional: Removes the shadow effect
//       ),
//     );
//   }
//
//   _header(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(0, 35, 0, 0),
//       child: SizedBox(
//         height: 70,
//         child: Card(
//           color: const Color(0xfff6f5f5),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(2.0),
//           ),
//           elevation: 5,
//           child: Consumer<AddressProvider>(
//             builder: (context, home, child) {
//               return Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Address Icon or CircularProgressIndicator
//                   SizedBox(
//                     height: 60,
//                     width: 100,
//                     child: SrankIcon(
//                       onPressed: () {
//                         Get.toNamed('/location');
//                       },
//                       text: home.placemark != null
//                           ? home.placemark!.subLocality ??
//                               "Unknown" // Show address if available
//                           : "please wait...", // Show loading if no address yet
//                     ),
//                   ),
//                   // Logo Column
//                   const Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Padding(
//                         padding: EdgeInsets.fromLTRB(0, 0, 25, 0),
//                         child: SizedBox(
//                           width: 150,
//                           height: 25,
//                           child: Image(
//                             image: AssetImage("assets/images/logo.jpeg"),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   // Notifications Column
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       SizedBox(
//                         height: 60,
//                         child: SrankIcon(
//                           icon: Icons.notifications,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
//
//   _searchBar(context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
//       child: Card(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(15.0),
//         ),
//         elevation: 5,
//         margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 5.0),
//         child: ListTile(
//           title: Text(
//             'searchBusiness'.tr,
//             style: TextStyle(fontSize: 14),
//           ),
//           trailing: SrankIcon(icon: Icons.search, iconSize: 30),
//           onTap: () {
//             Get.toNamed('/searchScreen');
//           },
//         ),
//       ),
//     );
//   }
//
//   _bannerTopShow(BuildContext context) {
//     final imageUrls = Provider.of<UserProvider>(context).defaultTopBanners;
//     if (imageUrls.isEmpty) {
//       return Center(child: BannerSkleton());
//     }
//     return CarouselSlider.builder(
//       itemCount: imageUrls.length,
//       itemBuilder: (context, index, realIndex) {
//         return Image.network(imageUrls[index]);
//       },
//       options: CarouselOptions(
//         autoPlay: true,
//         enlargeCenterPage: true,
//         aspectRatio: 20 / 9,
//         viewportFraction: 1,
//       ),
//     );
//   }
//
//   _bannerMiddleShow(BuildContext context) {
//     final imageUrls = Provider.of<UserProvider>(context).defaultMiddleBanners;
//     if (imageUrls.isEmpty) {
//       return Center(child: BannerSkleton());
//     }
//     return CarouselSlider.builder(
//       itemCount: imageUrls.length,
//       itemBuilder: (context, index, realIndex) {
//         return Image.network(imageUrls[index]);
//       },
//       options: CarouselOptions(
//         autoPlay: true,
//         enlargeCenterPage: true,
//         aspectRatio: 1 / 1,
//         viewportFraction: 1,
//       ),
//     );
//   }
//
//   _bannerBottomShow(BuildContext context) {
//     final imageUrls = Provider.of<UserProvider>(context).defaultBottomBanners;
//     if (imageUrls.isEmpty) {
//       return Center(child: BannerSkleton());
//     }
//     return CarouselSlider.builder(
//       itemCount: imageUrls.length,
//       itemBuilder: (context, index, realIndex) {
//         return Image.network(imageUrls[index]);
//       },
//       options: CarouselOptions(
//         autoPlay: true,
//         enlargeCenterPage: true,
//         aspectRatio: 20 / 9,
//         viewportFraction: 1,
//       ),
//     );
//   }
//
//   _category(BuildContext context) {
//     final category = Provider.of<UserProvider>(context).category;
//     if (category.isEmpty) {
//       return Center(child: BannerSkleton());
//     }
//
//
//
//     return Container(
//       color: Colors.white,
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SranKText(
//                   TxtName:
//                       "${'businessCategory'.tr} ${category.length.toString()}",
//                   Txtsize: 18,
//                   Txtfontweight: FontWeight.bold,
//                 ),
//                 // View All Button
//                 Center(
//                   child: Container(
//                     height: 30, // Button height
//                     width: 100, // Button width
//                     decoration: BoxDecoration(
//                       color: Colors.green, // Button color
//                       borderRadius:
//                           BorderRadius.circular(20), // Rounded corners
//                     ),
//                     child: TextButton(
//                       onPressed: () {
//                         Get.toNamed('/viewAll', arguments: {
//                           'category':
//                               category, // Assuming category is a list of Category objects
//                           'message':
//                               'businessCategory'.tr, // Your string message
//                         });
//                       },
//                       child: Row(
//                         mainAxisAlignment:
//                             MainAxisAlignment.center, // Center content
//                         children: [
//                           Text(
//                             'viewAll'.tr,
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Icon(
//                             Icons.arrow_forward, // Right arrow
//                             color: Colors.black,
//                             size: 18, // Icon size
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           CustomDivider(),
//           GridView.builder(
//             padding: EdgeInsets.all(4),
//             itemCount: 12,
//             shrinkWrap: true, // Ensures GridView doesn't take up all space
//             physics: NeverScrollableScrollPhysics(), // Prevent scroll in GridView
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4, // Number of columns
//               crossAxisSpacing: 5.0, // Spacing between items
//               mainAxisSpacing: 5.0, // Spacing between items vertically
//               childAspectRatio: 1.0, // Aspect ratio of each item
//             ),
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   Provider.of<RecomendedServices>(context, listen: false)
//                       .RecomendedListCheck(category[index]);
//                   var list = Provider.of<SubCategory>(context, listen: false)
//                       .subCategoryFilterFun(category[index].id);
//                   if (list.isNotEmpty) {
//                     Get.toNamed('/subViewAll', arguments: {
//                       'category':
//                           list, // Assuming category is a list of Category objects
//                       'data': category[index],
//                       'message':
//                           '${category[index].categoryName}', // Your string message
//                     });
//                   } else {
//                     Get.toNamed('/servicesPage', arguments: {
//                       'category': category[index],
//                     });
//                   }
//                 },
//                 child:category[index].id=='129' ?Center(
//                   child: Container(
//
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SizedBox(
//                           height:70,
//
//                           child: Lottie.asset(
//                             'assets/lottie/Animation - 1744886132062.json', // Use correct name here
//                             repeat: true,
//                           ),
//                         ),
//                         // const SizedBox(height: 5),
//                         SranKText(
//                           TxtName: capitalizeFirstLetter(str: category[index].categoryName ?? ''),
//                           Txtsize: 10,
//                           Txtfontweight: FontWeight.bold,
//                           textlength:20,
//                           textAlign: TextAlign.center,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ):
//                 homeShow(category[index])
//
//                 ,
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   _imageBanner(
//       {required BuildContext context,
//       required String txtName,
//       required String imagePath,
//       required VoidCallback calBack}) {
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(top: 0, right: 8, left: 14),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               SranKText(
//                 TxtName: txtName,
//                 Txtsize: 18,
//                 Txtfontweight: FontWeight.bold,
//               ),
//               new Container()
//             ],
//           ),
//         ),
//         GestureDetector(
//           onTap: calBack,
//           child: Container(
//             height: 90,
//             width: MediaQuery.of(context).size.width, // 90% of screen width
//             decoration: BoxDecoration(
//               image: DecorationImage(
//                 fit: BoxFit.fill,
//                 image: AssetImage(imagePath),
//                 colorFilter: ColorFilter.mode(
//                     Colors.black.withOpacity(0.1), BlendMode.softLight),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   _homeServices(BuildContext  context) {
//     final professionalSkills =
//         Provider.of<UserProvider>(context).professionalSkills;
//     if (professionalSkills.isEmpty) {
//       return Center(child: BannerSkleton());
//     }
//     return Container(
//       color: Colors.white,
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SranKText(
//                   TxtName:
//                       "${'homeServices'.tr} ${professionalSkills.length.toString()}",
//                   Txtsize: 18,
//                   Txtfontweight: FontWeight.bold,
//                 ),
//                 // View All Button
//                 Center(
//                   child: Container(
//                     height: 30, // Button height
//                     width: 100, // Button width
//                     decoration: BoxDecoration(
//                       color: Colors.green, // Button color
//                       borderRadius:
//                           BorderRadius.circular(20), // Rounded corners
//                     ),
//                     child: TextButton(
//                       onPressed: () {
//                         Get.toNamed('/viewAll', arguments: {
//                           'category':
//                               professionalSkills, // Assuming category is a list of Category objects
//                           'message': 'homeServices'.tr, // Your string message
//                         });
//                       },
//                       child: Row(
//                         mainAxisAlignment:
//                             MainAxisAlignment.center, // Center content
//                         children: [
//                           Text(
//                             'viewAll'.tr,
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Icon(
//                             Icons.arrow_forward, // Right arrow
//                             color: Colors.black,
//                             size: 18, // Icon size
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           CustomDivider(),
//           GridView.builder(
//             padding: EdgeInsets.all(4),
//             itemCount: 12,
//             shrinkWrap: true, // Ensures GridView doesn't take up all space
//             physics:
//                 NeverScrollableScrollPhysics(), // Prevent scroll in GridView
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4, // Number of columns
//               crossAxisSpacing: 5.0, // Spacing between items
//               mainAxisSpacing: 5.0, // Spacing between items vertically
//               childAspectRatio: 1.0, // Aspect ratio of each item
//             ),
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   Provider.of<RecomendedServices>(context, listen: false)
//                       .RecomendedListCheck(professionalSkills[index]);
//                   var list = Provider.of<SubCategory>(context, listen: false)
//                       .subCategoryFilterFun(professionalSkills[index].id);
//                   if (list.isNotEmpty) {
//                     Get.toNamed('/viewAll', arguments: {
//                       'category':
//                           list, // Assuming category is a list of Category objects
//                       'message':
//                           '${professionalSkills[index].categoryName}', // Your string message
//                     });
//                   } else {
//                     Get.toNamed('/servicesPage', arguments: {
//                       'category': professionalSkills[index],
//                     });
//                   }
//                 },
//                 child: homeShow(professionalSkills[index]),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   _popular(BuildContext context) {
//     List<Category> categories = convertPopularItemsToCategories(popularItem);
//     return Container(
//       color: Colors.white,
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SranKText(
//                   TxtName: "${'popular'.tr} ${popularItem.length.toString()}",
//                   Txtsize: 18,
//                   Txtfontweight: FontWeight.bold,
//                 ),
//                 new Container()
//               ],
//             ),
//           ),
//           CustomDivider(),
//           GridView.builder(
//             padding: EdgeInsets.all(4),
//             itemCount: categories.length,
//             shrinkWrap: true, // Ensures GridView doesn't take up all space
//             physics:
//                 NeverScrollableScrollPhysics(), // Prevent scroll in GridView
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4, // Number of columns
//               crossAxisSpacing: 5.0, // Spacing between items
//               mainAxisSpacing: 5.0, // Spacing between items vertically
//               childAspectRatio: 1.0, // Aspect ratio of each item
//             ),
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   Provider.of<RecomendedServices>(context, listen: false)
//                       .RecomendedListCheck(categories[index]);
//                   var list = Provider.of<SubCategory>(context, listen: false)
//                       .subCategoryFilterFun(categories[index].id);
//                   if (list.isNotEmpty) {
//                     Get.toNamed('/subViewAll', arguments: {
//                       'category':
//                           list, // Assuming category is a list of Category objects
//                       'data': categories[index],
//                       'message':
//                           '${categories[index].categoryName}', // Your string message
//                     });
//                   } else {
//                     Get.toNamed('/servicesPage', arguments: {
//                       'category': categories[index],
//                     });
//                   }
//                 },
//                 child: homeShow(categories[index]),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   _rentHire(BuildContext context) {
//     final category = Provider.of<UserProvider>(context).categoryWise;
//
//     if (category.isEmpty) {
//       return Center(child: BannerSkleton());
//     }
//
//     return Container(
//       color: Colors.white,
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SranKText(
//                   TxtName: "${'rentHire'.tr} ${category.length.toString()}",
//                   Txtsize: 18,
//                   Txtfontweight: FontWeight.bold,
//                 ),
//                 // View All Button
//                 Center(
//                   child: Container(
//                     height: 30, // Button height
//                     width: 100, // Button width
//                     decoration: BoxDecoration(
//                       color: Colors.green, // Button color
//                       borderRadius:
//                           BorderRadius.circular(20), // Rounded corners
//                     ),
//                     child: TextButton(
//                       onPressed: () {
//                         Get.toNamed('/viewAll', arguments: {
//                           'category':
//                               category, // Assuming category is a list of Category objects
//                           'message': 'rentHire'.tr, // Your string message
//                         });
//                       },
//                       child: Row(
//                         mainAxisAlignment:
//                             MainAxisAlignment.center, // Center content
//                         children: [
//                           Text(
//                             'viewAll'.tr,
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Icon(
//                             Icons.arrow_forward, // Right arrow
//                             color: Colors.black,
//                             size: 18, // Icon size
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           CustomDivider(),
//           GridView.builder(
//             padding: EdgeInsets.all(4),
//             itemCount: 8,
//             shrinkWrap: true, // Ensures GridView doesn't take up all space
//             physics:
//                 NeverScrollableScrollPhysics(), // Prevent scroll in GridView
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4, // Number of columns
//               crossAxisSpacing: 5.0, // Spacing between items
//               mainAxisSpacing: 5.0, // Spacing between items vertically
//               childAspectRatio: 1.0, // Aspect ratio of each item
//             ),
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   Provider.of<RecomendedServices>(context, listen: false)
//                       .RecomendedListCheck(category[index]);
//                   var list = Provider.of<SubCategory>(context, listen: false)
//                       .subCategoryFilterFun(category[index].id);
//                   if (list.isNotEmpty) {
//                     Get.toNamed('/subViewAll', arguments: {
//                       'category':
//                           list, // Assuming category is a list of Category objects
//                       'data': category[index],
//                       'message':
//                           '${category[index].categoryName}', // Your string message
//                     });
//                   } else {
//                     Get.toNamed('/servicesPage', arguments: {
//                       'category': category[index],
//                     });
//                   }
//                 },
//                 child: homeShow(category[index]),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   _goToSite(BuildContext context) {
//     return Center(
//       child: Container(
//         height: 50, // Adjust height as needed
//         width:
//             320, // Adjust width as needed. Should be smaller than screen width
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.green),
//           color: Colors.white, // Background color
//           borderRadius: BorderRadius.circular(5), // Border radius
//         ),
//         child: Center(
//           child: GestureDetector(
//             onTap: _launchURL, // Open the link on tap
//             child: RichText(
//               textAlign: TextAlign.center,
//               text: TextSpan(
//                 style: const TextStyle(
//                   color: Colors.black, // Default text color
//                   fontSize: 12.5, // Adjust font size as needed
//                   fontWeight: FontWeight.bold,
//                 ),
//                 children: <TextSpan>[
//                   TextSpan(
//                     text: 'youMayVisit'.tr,
//                   ),
//                   TextSpan(
//                     text: 'www.SrankBazaar.Com',
//                     style: const TextStyle(
//                       color: Colors.green, // Color for the clickable part
//                       decoration: TextDecoration.underline, // Underline the URL
//                     ),
//                     recognizer: TapGestureRecognizer()
//                       ..onTap = _launchURL, // Open the link on tap
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _launchURL() async {
//     const url = 'https://www.SrankBazaar.Com';
//     if (await canLaunch(url)) {
//       await launch(url);
//     } else {
//       throw 'Could not launch $url';
//     }
//   }
//
//   _videoPlayer(BuildContext context) {
//     final normalVideoDist =
//         Provider.of<UserProvider>(context).filteredNormalVideosDist;
//     final scheduledVideo =
//         Provider.of<UserProvider>(context).filteredSheduleVideo;
//     return Container(
//       child: Column(
//         children: [
//           Text("SEDULEVODEO:"),
//           if (scheduledVideo.isNotEmpty)
//             ...scheduledVideo.map((video) => Text(video.videoLink)).toList(),
//           Text("DISTROCTWISE VIDEO:"),
//           if (normalVideoDist.isNotEmpty)
//             ...normalVideoDist.map((video) => Text(video.videoLink)).toList(),
//         ],
//       ),
//     );
//   }
//
//   _recomended(BuildContext context) {
//     final recomended =
//         Provider.of<RecomendedServices>(context).recomendedServices;
//     if (recomended.isEmpty) {
//       return Center(child: Container());
//     }
//     return Column(
//       children: [
//         const SizedBox(
//           height: 10,
//         ),
//         Container(
//           color: Colors.white,
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     SranKText(
//                       TxtName:
//                           "${'recommendedForYou'.tr} ${recomended.length.toString()}",
//                       Txtsize: 18,
//                       Txtfontweight: FontWeight.bold,
//                     ),
//                     // View All Button
//                     Center(
//                       child: Container(
//                         height: 30, // Button height
//                         width: 100, // Button width
//                         decoration: BoxDecoration(
//                           color: Colors.green, // Button color
//                           borderRadius:
//                               BorderRadius.circular(20), // Rounded corners
//                         ),
//                         child: TextButton(
//                           onPressed: () {
//                             Get.toNamed('/viewAll', arguments: {
//                               'category':
//                                   recomended, // Assuming category is a list of Category objects
//                               'message':
//                                   'recommendedForYou'.tr, // Your string message
//                             });
//                           },
//                           child: Row(
//                             mainAxisAlignment:
//                                 MainAxisAlignment.center, // Center content
//                             children: [
//                               Text(
//                                 'viewAll'.tr,
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               Icon(
//                                 Icons.arrow_forward, // Right arrow
//                                 color: Colors.black,
//                                 size: 18, // Icon size
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               GridView.builder(
//                 padding: EdgeInsets.all(4),
//                 itemCount: recomended.length,
//                 shrinkWrap: true, // Ensures GridView doesn't take up all space
//                 physics:
//                     NeverScrollableScrollPhysics(), // Prevent scroll in GridView
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 4, // Number of columns
//                   crossAxisSpacing: 5.0, // Spacing between items
//                   mainAxisSpacing: 5.0, // Spacing between items vertically
//                   childAspectRatio: 1.0, // Aspect ratio of each item
//                 ),
//                 itemBuilder: (context, index) {
//                   return GestureDetector(
//                     onTap: () {
//
//                       var list =
//                           Provider.of<SubCategory>(context, listen: false)
//                               .subCategoryFilterFun(recomended[index].id);
//                       if (list.isNotEmpty) {
//                         Get.toNamed('/subViewAll', arguments: {
//                           'category':
//                               list, // Assuming category is a list of Category objects
//                           'data': recomended[index], // Your string message
//                         });
//                       } else {
//                         Get.toNamed('/servicesPage', arguments: {
//                           'category': recomended[index],
//                         });
//                       }
//                     },
//                     child: homeShow(recomended[index]),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
//
//
