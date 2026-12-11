import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import '../CustomFunction.dart';
import '../CustomWidget/SrankText.dart';
import '../Model/Dynamic/Category.dart';
import 'BusinessSubCategory.dart';
import 'SelectedCategory.dart';
import 'UpdateFlowChartProvider.dart'; // Provider for selected categories

class SelectedSubCategory extends StatelessWidget {
  const SelectedSubCategory({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedCategories =
        context.watch<CategoryProvider>().selectedCategories;

    if (selectedCategories.isEmpty) {
      return Container();
    }

    final selectedCategoryId = selectedCategories.first.id;

    return Consumer2<SubCategory, SelectedSubCategoryProvider>(
      builder: (context, subCategoryProvider, selectedSubCategoryProvider, _) {
        List<Category> subCategories =
            subCategoryProvider.subCategoryFilterFun(selectedCategoryId);
        List<Category> selectedSubCategories =
            selectedSubCategoryProvider.selectedSubCategories;

        if (subCategories.isEmpty) return Container();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _openSubCategoryBottomSheet(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SranKText(TxtName: 'select_subcategory'.tr, Txtsize: 14),
                    SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 0,
                        children: [
                          ...selectedSubCategories.map((subCategory) {
                            return Chip(
                              label: Text(
                                capitalizeFirstLetter(
                                    str: subCategory.categoryName),
                                style: TextStyle(
                                    color: Colors.green.shade900, fontSize: 13),
                              ),
                              deleteIcon: Icon(Icons.close,
                                  color: Colors.green.shade700),
                              onDeleted: () {
                                selectedSubCategoryProvider
                                    .removeSubCategory(subCategory);
                              },
                              backgroundColor: Colors.green.shade100,
                              labelStyle:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            );
                          }),
                          ActionChip(
                            backgroundColor: Colors.green.shade200,
                            avatar: const Icon(Icons.add,
                                size: 18, color: Colors.black87),
                            label: Text(
                              "add".tr,
                              style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold),
                            ),
                            onPressed: () =>
                                _openSubCategoryBottomSheet(context),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: Colors.green.shade600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openSubCategoryBottomSheet(BuildContext context) {
    final selectedCategories =
        context.read<CategoryProvider>().selectedCategories;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            maxChildSize: 0.95,
            builder: (_, scrollController) {
              return Consumer2<SubCategory, SelectedSubCategoryProvider>(
                builder: (context, subCategoryProvider,
                    selectedSubCategoryProvider, _) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                    ),
                    child: StatefulBuilder(
                      builder: (context, setModalState) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Center(
                                  child: Text(
                                    "select_subcategories".tr,
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Center(
                                  child: SizedBox(
                                    width: 150,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade600,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                      ),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        final provider =
                                            context.read<UpdateFlowProvider>();
                                        provider.validateBusinessForm(
                                            false,
                                            context.read<CategoryProvider>(),
                                            context.read<SubCategory>(),
                                            context
                                                .read<
                                                    SelectedSubCategoryProvider>()
                                                .selectedSubCategories,
                                            false);
                                      },
                                      child: Text(
                                        'done'.tr,
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            ...selectedCategories.map((category) {
                              final selectedCategoryId = category.id;
                              List<Category> subCategories = subCategoryProvider
                                  .subCategoryFilterFun(selectedCategoryId);

                              if (subCategories.isEmpty) {
                                return const SizedBox();
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    capitalizeFirstLetter(
                                        str: category.categoryName),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: subCategories.map((subCategory) {
                                      final isSelected =
                                          selectedSubCategoryProvider
                                              .selectedSubCategories
                                              .any((selected) =>
                                                  selected.id ==
                                                  subCategory.id);
                                      return GestureDetector(
                                        onTap: () {
                                          setModalState(() {
                                            selectedSubCategoryProvider
                                                .toggleSubCategory(subCategory);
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
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            capitalizeFirstLetter(
                                                str: subCategory.categoryName),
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
                                  const SizedBox(height: 20),
                                ],
                              );
                            }),
                          ],
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class SelectedSubCategoryProvider with ChangeNotifier {
  final List<Category> _selectedSubCategories = [];

  List<Category> get selectedSubCategories => _selectedSubCategories;

  void addSubCategory(Category subCategory) {
    if (!_selectedSubCategories.contains(subCategory)) {
      _selectedSubCategories.add(subCategory);
      notifyListeners();
    }
  }

  void removeSubCategory(Category subCategory) {
    _selectedSubCategories.remove(subCategory);
    notifyListeners();
  }

  void toggleSubCategory(Category subCategory) {
    if (_selectedSubCategories.contains(subCategory)) {
      _selectedSubCategories.remove(subCategory);
    } else {
      _selectedSubCategories.add(subCategory);
    }
    notifyListeners();
  }

  void clearSelectedSubCategories() {
    _selectedSubCategories.clear();
    notifyListeners();
  }
}
