import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import '../../RenderWidget/CustomRender.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';

class DigitalPoster extends StatefulWidget {
  const DigitalPoster({super.key});

  @override
  State<DigitalPoster> createState() => _DigitalPosterState();
}

class _DigitalPosterState extends State<DigitalPoster> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final user = userProvider.user;
      userProvider.fetchDigitalPoster(user);

      if (user == null ||
          user.profilePicture ==
              'https://srankbazaar.com//images/User%20defult%20logo.jpg' ||
          (user.address).isEmpty) {
        Future.delayed(const Duration(seconds: 1), () {
          showTopSnackBar(
            context,
            "🎉 Please update your profile to enjoy a better experience.",
          );
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final posterList = Provider.of<UserProvider>(context).DigitalPosterdata;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColor.topBars,
        title: const Text('Digital Poster'),
      ),
      body: (posterList.isEmpty)
          ? Center(child: PlatformProgress())
          : SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const SranKText(TxtName: 'Select Poster Category'),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: posterList.length,
                      itemBuilder: (context, index) {
                        final poster = posterList[index];

                        return GestureDetector(
                          onTap: () async {
                            final user = context.read<UserProvider>().user;
                            if (user == null) {
                              showTopSnackBar(
                                  context, "⚠️ Please log in first.");
                              return;
                            }

                            final posterResponse =
                                await SrankBazaar.fetchDigitalPosterList(
                                    user, poster.id);

                            if (posterResponse != null &&
                                // ignore: unnecessary_null_comparison
                                posterResponse.data != null) {
                              final posters = posterResponse.data;
                              if (posters.isNotEmpty) {
                                Get.toNamed('/digitalPosterList', arguments: {
                                  "/posterList": posters,
                                  "/businessId": poster.id,
                                  "/path": ""
                                });
                              } else {
                                showTopSnackBar(context, "😔 Coming Soon");
                              }
                            } else {
                              showTopSnackBar(
                                  context, "❌ Failed to load posters");
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedImage(
                                imageUrl: poster.image,
                                height: 100,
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
