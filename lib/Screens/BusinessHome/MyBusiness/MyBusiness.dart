import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../Constant/ConstantColor.dart';
import '../../../CustomFunction.dart';
import '../../../CustomWidget/SrankIconsButton.dart';
import '../../../CustomWidget/SrankText.dart';
import '../../../Route/RoutesNames.dart';
import '../../../SrankBazaar.dart';
import '../../../StateManagement/CustomScrollProvider.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';
import 'BusinessListCard.dart';

class MyBusiness extends StatelessWidget {
  const MyBusiness({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final poster = arguments['/digitalPosterPreview'];
    final userProvider = arguments['/UserData'];
    final bool businessnaviget = arguments['/navigate'] ?? false;
    final businessList = businessnaviget
        ? Provider.of<UserProvider>(context).businessListAprroved
        : Provider.of<UserProvider>(context).businessList;

    if (businessList.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offNamed(Routes.addBusinessList); // Safe navigation
      });

      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // Top Bar
          Container(
            width: MediaQuery.of(context).size.width,
            height: 100,
            color: CustomColor.topBars,
            child: Padding(
              padding: const EdgeInsets.only(left: 10, top: 60),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: const SrankIcon(
                      icon: Icons.arrow_back_ios_new_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SranKText(
                    TxtName: "my_business".tr,
                    Txtsize: 25,
                    Txtfontweight: FontWeight.bold,
                    textlength: 100,
                  ),
                ],
              ),
            ),
          ),

          // Business List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: businessList.length,
              itemBuilder: (context, index) {
                final business = businessList[index];

                return FutureBuilder<int>(
                  future: SrankBazaar.businessCompletion(
                      buid: business.businessId ?? ""),
                  builder: (context, snapshot) {
                    final int comp = snapshot.data ?? 0;

                    return GestureDetector(
                      onTap: () async {
                        if (businessnaviget) {
                          Get.toNamed('/digitalPosterPreview', arguments: {
                            "/digitalPosterPreview": poster,
                            "/UserData": userProvider,
                            "/businessnsDetails": business,
                          });
                        } else {
                          final results = await Future.wait([
                            SrankBazaar.businessShowImage(
                                business.businessId ?? ""),
                            SrankBazaar.businessViewService(
                                business.businessId ?? ""),
                            SrankBazaar.businessViewProduct(
                                business.businessId ?? ""),
                            SrankBazaar.businessShowHour(
                                business.businessId ?? ""),
                          ]);

                          final businessImages = results[0];
                          final businessServices = results[1];
                          final businessProduct = results[2];
                          final businessHours = results[3];

                          final provider = Provider.of<ScrollStateProvider>(
                              context,
                              listen: false);
                          provider.reviewModelMessFun(business.businessId!);
                          provider.reviewCountFun(business.businessId!);
                          provider.fetchCampaignData(business.businessId!);

                          Get.toNamed('/myBusinessDetails', arguments: {
                            '/myBusinessInfo': business,
                            '/myBusinessHours': businessHours,
                            '/myBusinessImages': businessImages,
                            '/myBusinessServices': businessServices,
                            '/myBusinessProduct': businessProduct,
                          });
                        }
                      },
                      child: BusinessListCard(
                        business: business,
                        percentage: comp,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}