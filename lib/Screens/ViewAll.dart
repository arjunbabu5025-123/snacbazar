import 'package:search_app_bar_page/search_app_bar_page.dart';
import 'package:srankbazaar/Constant/AppFonts.dart';
import '../Comptech.dart';
import '../Model/Dynamic/Category.dart';
import '../RenderWidget/CustomRender.dart';
import '../StateManagement/BusinessSubCategory.dart';
import '../StateManagement/RecomendedServices.dart';

class ViewAll extends StatelessWidget {
  const ViewAll({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final List<Category> category = arguments['category'] ?? [];
    final String message = arguments['message'] ?? 'Explore';
    final List<Map<String, dynamic>> categoryItems = category.map((c) {
      return {
        "title": c.categoryName,
        "categoryObj": c,
      };
    }).toList();
    return SearchAppBarPage<Map<String, dynamic>>(
      searchAppBarActions: <Widget>[
        SranKText(
          TxtName: 'search'.tr,
          textStyle: AppFonts.firaSans(size: 20),
        )
      ],
      searchAppBarBackgroundColor: Colors.green.shade200,
      searchAppBarTitle: Text(capitalizeFirstLetter(str: message)),
      searchAppBarHintText: "search_Category".tr,
      listFull: categoryItems,
      stringFilter: (item) => item['title'], // ✅ only search in title
      filtersType: FiltersTypes.contains,
      obxListBuilder: (context, list, isModSearch) {
        final displayList = isModSearch ? list : categoryItems;
        if (displayList.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: Text(
                "Ohh! Sorry No Result Found",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
          );
        }

        return SafeArea(
          child: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.shade50,
                  Colors.green.shade50,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: GridView.builder(
              padding: const EdgeInsets.all(4),
              itemCount: displayList.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final item = displayList[index];
                final cat = item['categoryObj'] as Category;

                return InkWell(
                  onTap: () {
                    Provider.of<RecomendedServices>(context, listen: false)
                        .RecomendedListCheck(cat);

                    var subList =
                        Provider.of<SubCategory>(context, listen: false)
                            .subCategoryFilterFun(cat.id);

                    if (subList.isNotEmpty) {
                      Get.toNamed('/subViewAll', arguments: {
                        'category': subList,
                        'data': cat,
                        'message': cat.categoryName,
                      });
                    } else {
                      Get.toNamed('/servicesPage',
                          arguments: {'category': cat});
                    }
                  },
                  child: homeShowContainer(cat),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
