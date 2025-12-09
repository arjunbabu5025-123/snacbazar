import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/extensionCode.dart';

import '../../../CustomFunction.dart';
import '../../../RenderWidget/CustomRender.dart';
import '../../../Route/RoutesNames.dart';
import '../../../SrankBazaar.dart';
import '../../../StateManagement/CustomProvider.dart';
import '../../../StateManagement/UpdateFlowChartProvider.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';


class AddBusinessDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final businessList = Provider.of<UserProvider>(context).businessList;
    return Scaffold(
      backgroundColor:CustomColor.backgroundBar ,
      appBar: AppBar(
        backgroundColor: CustomColor.topBars,
        title: Text('addBusinessDetails'.tr),
      ),
      body: businessList.isEmpty
          ? SafeArea(
            child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset('assets/images/logo/businesslisting.jpg'),
                    Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Consumer<CustomProvider>(
                            builder: (context, provider, child) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'SrankBazaar!',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 30,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: provider.changer,
                                        icon: Icon(
                                          provider.data
                                              ? Icons.keyboard_arrow_up
                                              : Icons.keyboard_arrow_down,
                                          color: Colors.green,
                                        ),
                                        label: Text(
                                          provider.data
                                              ? "View Less"
                                              : "View More",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.green,
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          backgroundColor:
                                              Colors.green.withOpacity(0.1),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Shop Ho Ya Service – SrankBazaar Pe Sabka Business Online FREE!',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Container(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text(
                                      '*  We are excited to showcase your business to our community.',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (provider.data)
                                    _readMe(context), // This should show now
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    _AddList(context),
                  ],
                ),
              ),
          )
          : SafeArea(
            child: Column(
                children: [
                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Business List
                          ListView.builder(
                            physics: NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: businessList.length,
                            itemBuilder: (context, index) {
                              final business = businessList[index];
                              return addBusinessList(business).onTap(() async {
                                final results = await Future.wait([
                                  SrankBazaar.businessShowImage(
                                      business.businessId!),
                                  SrankBazaar.businessViewService(
                                      business.businessId!),
                                  SrankBazaar.businessViewProduct(
                                      business.businessId!),
                                  SrankBazaar.businessRating(
                                      business.businessId!),
                                  SrankBazaar.businessShowHour(
                                      business.businessId!),
                                ]);
                                final businessImages = results[0];
                                final businessServices = results[1];
                                final businessProduct = results[2];
                                final businessRating = results[3];
                                final businessHours = results[4];
                                Get.toNamed('/myBusinessDetails', arguments: {
                                  '/myBusinessInfo': business,
                                  '/myBusinessHours': businessHours,
                                  '/myBusinessImages': businessImages,
                                  '/myBusinessServices': businessServices,
                                  '/myBusinessProduct': businessProduct,
                                  '/myBusinessRating': businessRating,
                                });
                              });
                            },
                          ),
            
                          SizedBox(
                            height: 20,
                          ),
                          // SrankBazaar Section
                          Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Consumer<CustomProvider>(
                              builder: (context, provider, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'SrankBazaar!',
                                          style: TextStyle(
                                            color: Colors.green,
                                            fontSize: 30,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: provider.changer,
                                          icon: Icon(
                                            provider.data
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                            color: Colors.green,
                                          ),
                                          label: Text(
                                            provider.data
                                                ? "View Less"
                                                : "View More",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.green,
                                            ),
                                          ),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            backgroundColor:
                                                Colors.green.withOpacity(0.1),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Shop Ho Ya Service – SrankBazaar Pe Sabka Business Online FREE!',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                    Container(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text(
                                        '*  We are excited to showcase your business to our community.',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (provider.data) _readMe(context),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            
                  // // Fixed Button at Bottom
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  //   child: SrankButton(
                  //     text: 'Add More Business'.tr,
                  //     onPressed: () {
                  //
                  //     },
                  //   ),
                  // ),
                  _AddList(context),
                  SizedBox(
                    height: 10,
                  )
                ],
              ),
          ),
    );
  }
  //
  // _AddList(BuildContext context){
  //   return  Container(
  //     padding:
  //     const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black12,
  //           blurRadius: 8,
  //           offset: const Offset(0, -2),
  //         ),
  //       ],
  //       borderRadius: const BorderRadius.only(
  //         topLeft: Radius.circular(16),
  //         topRight: Radius.circular(16),
  //       ),
  //     ),
  //     child: Column(
  //       mainAxisSize: MainAxisSize.min,
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           "Upload your new business ad banner:",
  //           style: TextStyle(fontSize: 12, color: Colors.black54),
  //         ),
  //         const SizedBox(height: 6),
  //         SizedBox(
  //           width: double.infinity,
  //           height: 42,
  //           child: ElevatedButton.icon(
  //             icon: const Icon(Icons.cloud_upload_outlined,
  //                 size: 18, color: Colors.white),
  //             label: const Text(
  //               'Upload New Business',
  //               style: TextStyle(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: Colors.white),
  //             ),
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: CustomColor.primaryColor,
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(24),
  //               ),
  //               elevation: 2,
  //             ),
  //             onPressed: () {
  //               Provider.of<UpdateFlowProvider>(context,
  //                   listen: false)
  //                   .removeBusinessId;
  //               Get.offNamed('/addBusinessList');
  //             },
  //           ),
  //         ),
  //         const SizedBox(height: 12),
  //         const Text(
  //           "Promote your professional services here:",
  //           style: TextStyle(fontSize: 12, color: Colors.black54),
  //         ),
  //         const SizedBox(height: 6),
  //         SizedBox(
  //           width: double.infinity,
  //           height: 42,
  //           child: ElevatedButton.icon(
  //             icon: const Icon(Icons.cloud_upload_outlined,
  //                 size: 18, color: Colors.white),
  //             label: const Text(
  //               'Upload Professional',
  //               style: TextStyle(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: Colors.white),
  //             ),
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: Colors.blue.shade600,
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(24),
  //               ),
  //               elevation: 2,
  //             ),
  //             onPressed: () {
  //               Provider.of<UpdateFlowProvider>(context,
  //                   listen: false)
  //                   .removeBusinessId;
  //               Get.offNamed('/addBusinessList',arguments: {
  //                 "/data":true
  //               });
  //             },
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  _AddList(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: buildCard(
            context,
            imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR4WcXH2_LHfxK9yr9T8Gy2RdSigjafVzlZCA&s",
            buttonColor: Colors.blue.shade600,
            buttonText: "Add Business",
            buttonIcon: FontAwesomeIcons.briefcase,
            description:
            "For Retailers, Traders, Manufacturers & Service Providers",
            onPressed: () {
                            Provider.of<UpdateFlowProvider>(context,
                                listen: false)
                                .removeBusinessId;
                            Get.offNamed(Routes.addBusinessList);
            },
          ),
        ),
        Expanded(
          child: buildCard(
            context,
            imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQeGN3FnprEhddUxjus_h14cPdpLBXIi3L4hw&s",
            buttonColor: Colors.green.shade600,
            buttonText: "Add Service",
            buttonIcon: FontAwesomeIcons.cogs,
            description:
            "For Plumbers, Drivers, Electricians, Beauticians, etc.",
            onPressed: () {
                            Provider.of<UpdateFlowProvider>(context,
                                listen: false)
                                .removeBusinessId;
                            Get.offNamed(Routes.addBusinessList,arguments: {
                              "/data":true
                            });
            },
          ),
        ),
      ],
    );
  }




  _readMe(BuildContext context) {
    return AnimatedCrossFade(
      firstChild: Container(),
      secondChild: Padding(
        padding: const EdgeInsets.only(top: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            SizedBox(height: 20),
            Text(
              'Enhanced Business Information',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Srank Bazaar allows you to provide detailed information about your business, such as contact details, business hours, services offered, and customer reviews. This comprehensive information helps potential customers make informed decisions.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Key Advantages:',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '*  SrankBazaar provides consistent and accurate information about your business.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '*  SrankBazaar positively impacts your local search rankings.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '*  We allow you to categorize your business appropriately.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '*  This targeted approach can lead to more qualified leads.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Customer Reviews and Feedback',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Business directories often include a review and rating system. Positive reviews can attract more customers, while negative feedback can provide valuable insights for improving your products or services.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
      crossFadeState: CrossFadeState.showSecond,
      duration: Duration(milliseconds: 300),
    );
  }
}
