import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../Model/Dynamic/Category.dart';
import '../../../StateManagement/BusinessSubCategory.dart'; // Assuming Category is a model class

class BusinessCategory extends StatelessWidget {
  const BusinessCategory({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ??
        {}; // Default to an empty map if no arguments are passed
    final List<Category> category =
        arguments['category'] ?? []; // Retrieve category list
    final String message = arguments['message'] ??
        'Default message'; // Retrieve the string message

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(message),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(8.0),
        itemCount: category.length,
        itemBuilder: (context, index) {
          final currentCategory =
              category[index]; // Get the category object at the given index

          return Column(
            children: [
              SizedBox(height: 5.0),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 30.0, // Increases the size of the CircleAvatar
                  backgroundImage: NetworkImage(
                      currentCategory.categoryImage), // Image URL for category
                ),
                title: Text(
                  currentCategory.categoryName,
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight:
                        FontWeight.bold, // Adds bold styling to the title
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    currentCategory.metaDescription,
                    style: TextStyle(
                      fontSize: 14.0,
                      color: Colors.grey[
                          700], // Subtitle text in a gray color for readability
                    ),
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis, // Ensures text does not overflow
                  ),
                ),
                onTap: () {
                  // On tap, filter subcategories and navigate to the next page
                  var list = Provider.of<SubCategory>(context, listen: false)
                      .subCategoryFilterFun(currentCategory.id);
                  Get.toNamed('/viewAll', arguments: {
                    'category': list, // Passing filtered subcategory list
                    'message':
                        currentCategory.categoryName, // Passing category name
                  });
                },
              ),
              Divider(
                color:
                    Colors.grey[300], // Light gray color for the divider line
                thickness: 1.0, // Divider thickness
                indent:
                    70.0, // Indent to match the size of the leading icon (CircleAvatar)
                endIndent:
                    0.0, // End indent, can adjust based on layout preferences
              ),
            ],
          );
        },
      ),
    );
  }
}
