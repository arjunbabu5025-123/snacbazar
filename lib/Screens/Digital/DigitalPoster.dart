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
              'Create & Share your brand',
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
      ),
      body: (posterList.isEmpty)
          ? Center(child: PlatformProgress())
          : SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'selectPosterCategory'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: posterList.length,
                      itemBuilder: (context, index) {
                        final poster = posterList[index];

                        return GestureDetector(
                          onTap: () async {
                            final user = context.read<UserProvider>().user;
                            if (user == null) {
                              showTopSnackBar(context, "pleaseLoginFirst".tr);
                              return;
                            }

                            final posterResponse = await SrankBazaar.fetchDigitalPosterList(user, poster.id);

                            if (posterResponse != null && posterResponse.data != null) {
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
                              showTopSnackBar(context, "failedToLoadPosters".tr);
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
                                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.6),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                      child: Text(
                                        poster.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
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
