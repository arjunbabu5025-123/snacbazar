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
      appBar: AppBar(
        backgroundColor: CustomColor.topBars,
        title: const Text('Digital Posters'),
      ),
      body: allPosters.isEmpty
          ? const Center(child: Text("No posters found"))
          : SafeArea(
              child: Column(
                children: [
                  if (business == '6' && filterNames.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: filterNames.map((name) {
                          final isSelected = selectedFilter == name;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: ChoiceChip(
                              label: Text(name),
                              selected: isSelected,
                              onSelected: (_) {
                                selectedFilter = name;
                                applyFilter();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(10),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.75,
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
                                Get.toNamed('/myBusiness',
                                    arguments: arguments);
                              } else {
                                progress.hide();
                                Get.toNamed('/digitalPosterPreview',
                                    arguments: arguments);
                              }
                            } catch (e) {
                              progress.hide();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text("Failed to process poster: $e")),
                              );
                            }
                          },
                          child: Card(
                            elevation: 3,
                            child: AspectRatio(
                              aspectRatio: 3 / 4,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 30),
                                    child: CachedImage(imageUrl: poster.image),
                                  ),
                                  Positioned(
                                    bottom: height * 0.076,
                                    right: 0,
                                    child: FadeIn(
                                      duration: const Duration(seconds: 2),
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade100,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                height: 30,
                                                child: Lottie.asset(
                                                  'assets/lottie/Animation - 1747383253416.json',
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Text(
                                                'Preview',
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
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
