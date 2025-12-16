import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../Constant/ConstantColor.dart';
import '../../CustomFunction.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../Skleton/BannerSkleton.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';
import '../../StateManagement/BusinessSubCategory.dart';
import '../../StateManagement/RecomendedServices.dart';

class Services extends StatelessWidget {
  const Services({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final category = userProvider.professionalSkills;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            CustomColor.topBars,
            Colors.white,
            Colors.white,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 5, top: 5),
              child: Text(
                'Services',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            Expanded(
                child: SingleChildScrollView(
              child: Column(
                children: [
                  _bannerTopShow(context),
                  // Category list
                  ...category.map((item) {
                    return profileItem(
                      index: category.indexOf(item),
                      imageUrl: item.categoryImage,
                      name: item.categoryName,
                      description: item.metaDescription,
                      onTap: () {
                        final recommended = context.read<RecomendedServices>();
                        final subCategoryProvider = context.read<SubCategory>();

                        recommended.RecomendedListCheck(item);
                        var list =
                            subCategoryProvider.subCategoryFilterFun(item.id);

                        if (list.isNotEmpty) {
                          Get.toNamed('/subViewAll', arguments: {
                            'category': list,
                            'data': item,
                          });
                        } else {
                          Get.toNamed('/servicesPage', arguments: {
                            'category': item,
                          });
                        }
                      },
                    );
                  }).toList(),
                ],
              ),
            ))
          ],
        ),
      ),
    );
  }

  Widget _bannerTopShow(BuildContext context) {
    final imageUrls = Provider.of<UserProvider>(context).serviceTopBanner;
    if (imageUrls.isEmpty) {
      return Center(child: BannerSkleton());
    }
    return bannerServiceShow(imageUrls);
  }
}
