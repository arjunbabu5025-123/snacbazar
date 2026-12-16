import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'package:srankbazaar/CustomWidget/CustomDivider.dart';
import '../../Model/Dynamic/BusinessProfile.dart';
import '../../Model/Dynamic/Category.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../StateManagement/BusinessSubCategory.dart';
import '../../StateManagement/CustomProvider.dart';
import '../../StateManagement/CustomScrollProvider.dart';
import '../../StateManagement/RecomendedServices.dart';
import '../../StateManagement/UpdateFlowChartProvider.dart';
import 'package:search_app_bar_page/search_app_bar_page.dart';

import '../AccountSetting/BackEnd/AccountProvider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Category>? _lastCategories;
  Set<BusinessProfile>? _lastBusinesses;
  List<Map<String, dynamic>> _cachedAllItems = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        if (userProvider.allBusines.isEmpty) {
          await userProvider.fetchAllBusinessList();
        }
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
                  TxtName: 'recentVisit'.tr,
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
    final allCategories =
        context.select<UserProvider, List<Category>>((p) => p.category);
    final allBusinesses =
        context.select<UserProvider, Set<BusinessProfile>>((p) => p.allBusines);

    if (!identical(_lastCategories, allCategories) ||
        !identical(_lastBusinesses, allBusinesses)) {
      _lastCategories = allCategories;
      _lastBusinesses = allBusinesses;
      _cachedAllItems = [
        ...allCategories
            .map((c) => {"type": "category", "title": c.categoryName, "data": c}),
        ...allBusinesses.map((b) =>
            {"type": "business", "title": b.businessName ?? "", "data": b}),
      ];
    }
    final allItems = _cachedAllItems;

    return SearchAppBarPage<Map<String, dynamic>>(
      searchAppBarTitle: Text("explore".tr),
      searchAppBarHintText: "search_category".tr,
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
          return Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: Text(
                "no_results_found".tr,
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
                            Text(
                              "category".tr,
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
                            Text(
                              "business".tr,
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
