import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/CustomFunction.dart';
import 'package:srankbazaar/CustomWidget/SrankButton.dart';
import 'package:srankbazaar/Screens/AccountSetting/BackEnd/AccountProvider.dart';

import 'UpdateFlowChartProvider.dart';

class CategoryModel {
  final String id;
  final String categoryName;

  CategoryModel({required this.id, required this.categoryName});
}

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _selectedCategories = [];

  List<CategoryModel> get selectedCategories => _selectedCategories;

  void toggleCategory(CategoryModel category) {
    final exists = _selectedCategories.any((item) => item.id == category.id);
    if (exists) {
      _selectedCategories.removeWhere((item) => item.id == category.id);
    } else {
      _selectedCategories.add(category);
    }
    notifyListeners();
  }

  bool _addShow =
      true; // private backing field (optional if you want encapsulation)

  bool get addShow => _addShow;

  void setAddShow() {
    _addShow = true;
  }

  void setSelectedCategories(List<CategoryModel> categories,
      {bool addShow = true}) {
    _selectedCategories = categories;
    _addShow = addShow;
    notifyListeners();
  }

  void removeCategoryByName(String name) {
    _selectedCategories.removeWhere((item) => item.categoryName == name);
    notifyListeners();
  }

  void DeleteAll() {
    _selectedCategories = [];
    notifyListeners();
  }
}

class SelectCategoryWidget extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;

  const SelectCategoryWidget({
    super.key,
    required this.controller,
    this.errorText,
  });

  void _showCategorySelector(BuildContext context) {
    final userCategories =
        Provider.of<UserProvider>(context, listen: false).category;

    List<CategoryModel> allCategories = userCategories
        .map((e) => CategoryModel(id: e.id, categoryName: e.categoryName))
        .toList();
    List<CategoryModel> tempSelected =
        List.from(context.read<CategoryProvider>().selectedCategories);

    List<CategoryModel> filtered = List.from(allCategories);
    TextEditingController searchController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void filterCategories(String query) {
              setModalState(() {
                if (query.isEmpty) {
                  filtered = List.from(allCategories);
                } else {
                  filtered = allCategories
                      .where((item) => item.categoryName
                          .toLowerCase()
                          .contains(query.toLowerCase()))
                      .toList();
                }
              });
            }

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.75,
              maxChildSize: 0.95,
              builder: (_, scrollController) => SingleChildScrollView(
                controller: scrollController,
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text("select_categories".tr,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                            child: TextField(
                          controller: searchController,
                          onChanged: filterCategories,
                          decoration: InputDecoration(
                            hintText: "search_categories".tr,
                            hintStyle: TextStyle(color: Colors.green.shade600),
                            prefixIcon: Icon(Icons.search,
                                color: Colors.green.shade600),
                            filled: true,
                            fillColor: Colors.green.shade50,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 16),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        )),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 100,
                          child: SrankButton(
                            onPressed: () async {
                              context
                                  .read<CategoryProvider>()
                                  .setSelectedCategories(tempSelected);
                              controller.text = tempSelected
                                  .map((e) => capitalizeFirstLetter(
                                      str: e.categoryName))
                                  .join(', ');
                              Navigator.pop(context);
                            },
                            text: 'done'.tr,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: filtered.map((category) {
                        final isSelected =
                            tempSelected.any((item) => item.id == category.id);

                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              if (isSelected) {
                                tempSelected.removeWhere(
                                    (item) => item.id == category.id);
                              } else {
                                tempSelected.add(category);
                                // ✅ Clear error when a category is selected
                                Provider.of<UpdateFlowProvider>(context,
                                        listen: false)
                                    .clearFieldError('category');
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.green.shade50
                                  : Colors.grey.shade100,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.green
                                    : Colors.grey.shade400,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              capitalizeFirstLetter(str: category.categoryName),
                              style: TextStyle(
                                fontSize: 14,
                                color: isSelected
                                    ? Colors.green.shade700
                                    : Colors.black87,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategoriesProvider = context.watch<CategoryProvider>();
    final selectedCategories = selectedCategoriesProvider.selectedCategories;
    final errorText = context.select((UpdateFlowProvider provider) =>
        provider.fieldErrors['category']); // Get the category error text

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            if (selectedCategoriesProvider.addShow) {
              FocusScope.of(context).unfocus();
              _showCategorySelector(context);
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
              // border: Border.all(
              //   color: errorText != null ? Colors.red : Colors.green.shade300,
              // ),
            ),
            child: Wrap(
              spacing: 5,
              runSpacing: 0,
              children: [
                ...selectedCategories.map((category) {
                  return Chip(
                    backgroundColor: Colors.green.shade100,
                    label: Text(
                      capitalizeFirstLetter(str: category.categoryName),
                      style:
                          TextStyle(color: Colors.green.shade900, fontSize: 13),
                    ),
                    deleteIcon: selectedCategoriesProvider.addShow
                        ? Icon(Icons.close, color: Colors.green.shade700)
                        : Container(),
                    onDeleted: () {
                      if (selectedCategoriesProvider.addShow) {
                        context
                            .read<CategoryProvider>()
                            .removeCategoryByName(category.categoryName);
                        controller.text = context
                            .read<CategoryProvider>()
                            .selectedCategories
                            .map((e) => e.categoryName)
                            .join(', ');
                      }
                    },
                  );
                }),
                selectedCategoriesProvider.addShow
                    ? ActionChip(
                        backgroundColor: Colors.green.shade200,
                        avatar: const Icon(Icons.add,
                            size: 18, color: Colors.black87),
                        label: Text(
                          "add".tr,
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          _showCategorySelector(context);
                        },
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: Colors.green.shade600),
                        ),
                      )
                    : Container(),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 18.0),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
