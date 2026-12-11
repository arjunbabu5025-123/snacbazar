import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../CustomFunction.dart';
import '../Model/Dynamic/Category.dart';
import 'AccountSetting/BackEnd/AccountProvider.dart';

class SubViewAll extends StatelessWidget {
  const SubViewAll({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final List<Category> categories = arguments['category'] ?? [];
    final Category data = arguments['data'] ??
        Category(
            id: '',
            categoryName: '',
            categoryImage: '',
            parentCategory: '',
            haveChild: '',
            searchText: '',
            metaDescription: '',
            title: '',
            alt: '');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(capitalizeFirstLetter(str: data.categoryName.tr)),
      ),
      body: Column(
        children: [
          Consumer<UserProvider>(
            builder: (context, provider, child) {
              return provider.showSubCategoryBanners(data.id, context);
            },
          ),
          Expanded(
            child: ListOfContent(categories),
          ),
        ],
      ),
    );
  }

  Widget ListOfContent(List<Category> categories) {
    if (categories.isEmpty) {
      return Center(child: Text("no_data_found".tr));
    }

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Column(
          children: [
            const SizedBox(height: 5.0),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.white,
                radius: 30.0,
                backgroundImage: NetworkImage(category.categoryImage),
              ),
              title: Text(
                capitalizeFirstLetter(str: category.categoryName),
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Text(
                  category.metaDescription,
                  style: TextStyle(fontSize: 14.0, color: Colors.grey[700]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              onTap: () {
                Get.toNamed('/servicesPage', arguments: {
                  'category': categories[index],
                });
              },
            ),
            Divider(
              color: Colors.grey[300],
              thickness: 1.0,
              indent: 70.0,
              endIndent: 0.0,
            ),
          ],
        );
      },
    );
  }
}
