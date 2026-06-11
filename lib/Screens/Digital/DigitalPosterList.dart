import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'package:srankbazaar/CustomWidget/ProgressBarCustom.dart';
import '../../Model/Dynamic/PostershowDigital.dart';
import '../../Model/Dynamic/User.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';

class DigitalPosterList extends StatefulWidget {
  const DigitalPosterList({super.key});

  @override
  State<DigitalPosterList> createState() => _DigitalPosterListState();
}

class _DigitalPosterListState extends State<DigitalPosterList> {
  final Progressbar progress = Progressbar();
  List<Poster> allPosters = [];
  List<Poster> filteredPosters = [];
  List<String> filterNames = [];
  String selectedFilter = 'All';
  String business = '';
  late User userProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final Map arguments = Get.arguments ?? {};
      allPosters = List<Poster>.from(arguments['/posterList'] ?? []);
      business = arguments['/businessId'] ?? '';
      userProvider = context.read<UserProvider>().user!;

      if (business == '6') {
        filterNames = allPosters.map((e) => e.name.trim()).toSet().toList();
        filterNames.insert(0, 'All');
      }

      applyFilter();
    });
  }

  void applyFilter() {
    setState(() {
      if (selectedFilter == 'All') {
        filteredPosters = [...allPosters];
      } else {
        filteredPosters =
            allPosters.where((e) => e.name == selectedFilter).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'digital_poster'.tr,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            Text(
              'Select a template',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 70,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: allPosters.isEmpty
          ? Center(child: Text("noPostersFound".tr))
          : SafeArea(
              child: Column(
                children: [
                  if (business == '6' && filterNames.isNotEmpty)
                    Container(
                      height: 55,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: filterNames.length,
                        itemBuilder: (context, index) {
                          final name = filterNames[index];
                          final isSelected = selectedFilter == name;
                          return GestureDetector(
                            onTap: () {
                              selectedFilter = name;
                              applyFilter();
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF007BFF) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF007BFF) : Colors.grey.shade300,
                                ),
                                boxShadow: isSelected
                                    ? [BoxShadow(color: const Color(0xFF007BFF).withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3))]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : Colors.black87,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: filteredPosters.length,
                      itemBuilder: (context, index) {
                        final poster = filteredPosters[index];
                        return GestureDetector(
                          onTap: () async {
                            progress.show();
                            try {
                              final arguments = {
                                "/digitalPosterPreview": poster,
                                "/UserData": userProvider,
                              };
                              if (business == '2') {
                                progress.hide();
                                arguments["/navigate"] = true;
                                Get.toNamed('/myBusiness', arguments: arguments);
                              } else {
                                progress.hide();
                                Get.toNamed('/digitalPosterPreview', arguments: arguments);
                              }
                            } catch (e) {
                              progress.hide();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Failed to process poster: $e")),
                              );
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: [
                                  CachedImage(
                                    imageUrl: poster.image,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.4),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.remove_red_eye_outlined, color: Colors.white, size: 16),
                                          const SizedBox(width: 6),
                                          Text(
                                            'preview'.tr,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
