import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'package:srankbazaar/CustomWidget/CustomDivider.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../SrankBazaar.dart';
import '../../StateManagement/BusinessSubCategory.dart';
import '../../StateManagement/CustomProvider.dart';
import '../../StateManagement/CustomScrollProvider.dart';
import '../../StateManagement/RecomendedServices.dart';
import '../../StateManagement/UpdateFlowChartProvider.dart';
import 'package:search_app_bar_page/search_app_bar_page.dart';

import '../AccountSetting/BackEnd/AccountProvider.dart';

class SearchScreen extends StatefulWidget {
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        Provider.of<UserProvider>(context, listen: false)
            .fetchAllBusinessList();
      });
    });
  }

  SingleChildRenderObjectWidget _recomended(BuildContext context) {
    final recomended =
        Provider.of<RecomendedServices>(context).recomendedServices;
    if (recomended.isEmpty) {
      return Center(child: Container());
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  TxtName: 'recommendedForYou'.tr,
                  Txtsize: 14,
                  Txtfontweight: FontWeight.bold,
                  textlength: 100,
                ),
                // View All Button
                Center(
                  child: Container(
                    height: 30, // Button height
                    width: 100, // Button width
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(20), // Rounded corners
                    ),
                    child: TextButton(
                      onPressed: () {
                        Get.toNamed('/viewAll', arguments: {
                          'category':
                              recomended, // Assuming category is a list of Category objects
                          'message':
                              'recommendedForYou'.tr, // Your string message
                        });
                      },
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end, // Center content
                        children: [
                          Text(
                            'viewAll'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[900],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          GridView.builder(
            padding: EdgeInsets.all(4),
            itemCount: recomended.length >= 4 ? 4 : recomended.length,
            shrinkWrap: true, // Ensures GridView doesn't take up all space
            physics: NeverScrollableScrollPhysics(),
            // scrollDirection: A,// Prevent scroll in GridView
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, // Number of columns
              crossAxisSpacing: 5.0, // Spacing between items
              mainAxisSpacing: 5.0, // Spacing between items vertically
              childAspectRatio: 1.0, // Aspect ratio of each item
            ),
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  var list = Provider.of<SubCategory>(context, listen: false)
                      .subCategoryFilterFun(recomended[index].id);
                  if (list.isNotEmpty) {
                    Get.toNamed('/subViewAll', arguments: {
                      'category':
                          list, // Assuming category is a list of Category objects
                      'data': recomended[index], // Your string message
                    });
                  } else {
                    Get.toNamed('/servicesPage', arguments: {
                      'category': recomended[index],
                    });
                  }
                },
                child: Container(child: homeShowContainer(recomended[index])),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = Provider.of<UserProvider>(context).category;
    final allBusinesses = Provider.of<UserProvider>(context).allBusines;

    // Full list of items
    final allItems = [
      ...allCategories
          .map((c) => {"type": "category", "title": c.categoryName, "data": c}),
      ...allBusinesses.map((b) =>
          {"type": "business", "title": b.businessName ?? "", "data": b}),
    ];

    return SearchAppBarPage<Map<String, dynamic>>(
      searchAppBarTitle: const Text("Explore"),
      searchAppBarHintText: "Search categories or businesses",
      listFull: allItems,
      stringFilter: (item) => item["title"],
      filtersType: FiltersTypes.contains,
      obxListBuilder: (context, list, isModSearch) {
        // Show nothing if user hasn't typed
        if (!isModSearch) {
          return SafeArea(
              child: Column(
            children: [_recomended(context)],
          ));
        }

        if (list.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: Text(
                "No results found 🚀",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
          );
        }

        return SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, index) {
              final item = list[index];

              if (item["type"] == "category") {
                final category = item["data"];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    var subList =
                        Provider.of<SubCategory>(context, listen: false)
                            .subCategoryFilterFun(category.id);

                    if (subList.isNotEmpty) {
                      Get.toNamed('/viewAll', arguments: {
                        'category': subList,
                        'message': category.categoryName,
                      });
                    } else {
                      Get.toNamed('/servicesPage',
                          arguments: {'category': category});
                    }
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: (category.categoryImage != null &&
                                  category.categoryImage!.isNotEmpty)
                              ? CachedImage(
                                  imageUrl: category.categoryImage!,
                                  width: 48,
                                  height: 48,
                                )
                              : Icon(Icons.category,
                                  size: 24, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SranKText(
                              TxtName: "${category.categoryName}".tr,
                              Txtsize: 12,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Category",
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.grey.shade600, size: 24),
                      CustomDivider()
                    ],
                  ),
                );
              } else {
                final business = item["data"];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final provider = Provider.of<ScrollStateProvider>(context,
                        listen: false);
                    provider.reviewModelMessFun(business.businessId!);
                    provider.reviewCountFun(business.businessId!);

                    Provider.of<CustomProvider>(context, listen: false)
                        .resetAll();
                    Provider.of<TabProvider>(context, listen: false)
                        .resetIndex();

                    final results = await Future.wait([
                      SrankBazaar.businessShowImage(business.businessId!),
                      SrankBazaar.businessViewService(business.businessId!),
                      SrankBazaar.businessViewProduct(business.businessId!),
                    ]);

                    Get.toNamed(
                      '/showBusinessDetails/${Uri.encodeComponent(business.businessName.toString())}',
                      arguments: {
                        '/businessProfile': business,
                        '/businessImage': results[0],
                        '/businessViewService': results[1],
                        '/businessProduct': results[2],
                      },
                    );
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.green.shade100,
                        child: ClipOval(
                          child: (business.businessImage != null &&
                                  business.businessImage!.isNotEmpty)
                              ? CachedImage(
                                  imageUrl: business.businessImage!,
                                  width: 48,
                                  height: 48,
                                )
                              : Icon(Icons.business,
                                  size: 24, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SranKText(
                              TxtName: "${business.businessName}".tr,
                              Txtsize: 12,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Business",
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.grey.shade600, size: 24),
                      CustomDivider()
                    ],
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }
}
