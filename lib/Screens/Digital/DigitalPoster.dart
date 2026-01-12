import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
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
              "updateProfileMessage".tr,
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
        title: Text('digital_poster'.tr),
      ),
      body: (posterList.isEmpty)
          ? Center(child: PlatformProgress())
          : SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  SranKText(TxtName: 'selectPosterCategory'.tr),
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
                                  context, "pleaseLoginFirst".tr);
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
                                showTopSnackBar(context, "comingSoon".tr);
                              }
                            } else {
                              showTopSnackBar(
                                  context, "failedToLoadPosters".tr);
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
