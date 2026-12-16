import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import 'package:srankbazaar/UserRepository.dart';
import '../../CustomFunction.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../../Model/Dynamic/BusinessProfile.dart';
import '../../Model/Dynamic/Category.dart';
import '../../RenderWidget/BusinessCardWidget.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';
import '../../StateManagement/AdressProvider.dart';
import '../../StateManagement/BussinessProfileProvider.dart';
import '../../StateManagement/CustomProvider.dart';
import '../../StateManagement/CustomScrollProvider.dart';
import '../../StateManagement/FilterProvider.dart';
import '../../StateManagement/UpdateFlowChartProvider.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  late Category categories;
  late Future<List<BusinessProfile>> _futureBusinessList;
  List<BusinessProfile>? _appliedItems;

  @override
  void initState() {
    super.initState();
    final Map arguments = Get.arguments ?? {};
    categories = arguments['category'];
    _futureBusinessList =
        Provider.of<BusinessProfileProvider>(context, listen: false)
            .fetchCategory(
      categories.id,
      Provider.of<AddressProvider>(context, listen: false).position,
    );
  }

  void _applyFilters() {
    final filter = Provider.of<FilterProvider>(context, listen: false);
    Provider.of<FilteredBusinessProvider>(context, listen: false)
        .applyFilters(filter: filter);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(capitalizeFirstLetter(str: categories.categoryName.tr)),
        backgroundColor: Colors.green,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Consumer<UserProvider>(
              builder: (context, provider, child) {
                return provider.showSubCategoryBanners(categories.id, context);
              },
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverToBoxAdapter(child: _buildFilters()),
          FutureBuilder<List<BusinessProfile>>(
            future: _futureBusinessList,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: PlatformProgress()),
                );
              } else if (snapshot.hasError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text("something_went_wrong".tr)),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 30),
                        Image.asset('assets/images/not-founds.png'),
                        SranKText(TxtName: "noBusinessAvailable".tr),
                      ],
                    ),
                  ),
                );
              } else {
                if (!identical(_appliedItems, snapshot.data)) {
                  _appliedItems = snapshot.data;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    Provider.of<FilteredBusinessProvider>(context,
                            listen: false)
                        .setAllItems(snapshot.data!, context);
                  });
                }

                return Consumer<FilteredBusinessProvider>(
                  builder: (context, provider, child) {
                    return SliverList.builder(
                      itemCount: provider.filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = provider.filteredItems[index];

                        return GestureDetector(
                          onTap: () async {
                            if (UserRepository.getSUID() == null) {
                              Get.toNamed('/login');
                              return;
                            }
                            SrankBazaar.championUpdate(
                                businessId: item.businessId!,
                                clickedSrankId: UserRepository.getSUID());
                            final scrollProvider =
                                Provider.of<ScrollStateProvider>(context,
                                    listen: false);
                            scrollProvider
                                .reviewModelMessFun(item.businessId!);
                            scrollProvider.reviewCountFun(item.businessId!);
                            Provider.of<CustomProvider>(context, listen: false)
                                .resetAll();
                            Provider.of<TabProvider>(context, listen: false)
                                .resetIndex();

                            final results = await Future.wait([
                              SrankBazaar.businessShowImage(item.businessId!),
                              SrankBazaar.businessViewService(item.businessId!),
                              SrankBazaar.businessViewProduct(item.businessId!),
                            ]);

                            Get.toNamed(
                              '/showBusinessDetails/${Uri.encodeComponent(item.businessName.toString())}',
                              arguments: {
                                '/businessProfile': item,
                                '/businessImage': results[0],
                                '/businessViewService': results[1],
                                '/businessProduct': results[2],
                              },
                            );
                          },
                          child: BusinessCardWidget(
                            list: item, // pass it down
                          ),
                        );
                      },
                    );
                  },
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildDropdown(label: 'shortBy'.tr, valueKey: 'shortBy'),
          _buildDropdown(label: 'businessType'.tr, valueKey: 'businessType'),
          _buildDropdown(label: 'rating'.tr, valueKey: 'rating'),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String valueKey,
  }) {
    return Consumer2<FilterProvider, FilteredBusinessProvider>(
      builder: (context, filterProvider, businessProvider, child) {
        String value = '';
        List<Map<String, String>> list = [];

        switch (valueKey) {
          case 'shortBy':
            value = filterProvider.shortBy;
            list = filterProvider.shortByList;
            break;
          case 'businessType':
            value = filterProvider.businessType;
            list = filterProvider.businessTypeList;
            break;
          case 'rating':
            value = filterProvider.rating;
            list = filterProvider.ratingList;
            break;
        }

        return SizedBox(
          height: 45,
          width: valueKey == 'businessType' ? 160 : 120,
          child: Stack(
            children: [
              Container(
                margin: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(2, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.only(top: 6),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isDense: true,
                    value: value,
                    isExpanded: true,
                    menuMaxHeight: 350,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Colors.green),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    items: list.map<DropdownMenuItem<String>>((data) {
                      return DropdownMenuItem<String>(
                        value: data['value'],
                        child: Center(
                          child: Text(
                            data['title']!.tr,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        switch (valueKey) {
                          case 'shortBy':
                            filterProvider.shortByFun(newValue);
                            break;
                          case 'businessType':
                            filterProvider.businessTypeFun(newValue);
                            break;
                          case 'rating':
                            filterProvider.ratingFun(newValue);
                            break;
                        }
                        _applyFilters();
                      }
                    },
                  ),
                ),
              ),
              Positioned(
                left: 10,
                top: 0,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
