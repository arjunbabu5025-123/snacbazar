import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/Config/rate_app.dart';
import 'package:srankbazaar/Constant/AppFonts.dart';
import 'package:srankbazaar/Constant/ConstantString.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../../Constant/ConstList.dart';
import '../../CustomHelperClass/CustomWidget.dart';
import '../../CustomHelperClass/DecorationFuntion.dart';
import '../../CustomWidget/BottomSheets.dart';
import '../../CustomWidget/Modern.dart';
import '../../CustomWidget/SrankContainer.dart';
import '../../Database/DBHelper.dart';
import '../../Model/Dynamic/Category.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../Skleton/BannerSkleton.dart';
import '../../StateManagement/StateProvider.dart';
import 'package:srankbazaar/bittudev.dart';
import '../ReferCoin/BackEnd/ReferHelper.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  final AppRating appRating = AppRating();
  bool isDarkMode = false;
  final ScrollController _scrollController = ScrollController();
  int currentIndex = 0;
  Timer? autoScrollTimer;

  @override
  void initState() {
    super.initState();
    appRating.rateApp(context);
    _initDataHome();
    autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (serviceList.isEmpty) return;
      currentIndex += 2;
      if (currentIndex >= serviceList.length) {
        currentIndex = 0; // वापस start पर
      }

      // scroll karna
      _scrollController.animateTo(
        currentIndex * 170.0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _initDataHome() async {
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final userProvider = context.read<UserProvider>();
        final subCategoryProvider = context.read<SubCategory>();
        await userProvider.initFCMToken();
        await userProvider.fetchUserData();
        await userProvider.fetchBanners();
        await userProvider.fetchBusinessList();
        await subCategoryProvider.fetchCategory();
        await userProvider.fetchCategoryWise();
        await userProvider.fetchBusinessList();
      });
    });
  }

  Future<void> _initData() async {
    await DBHelper.getInstance.showAllTables();
    Provider.of<StateProvider>(context, listen: false).loadStatesFromAsset();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final addressProvider =
            Provider.of<AddressProvider>(context, listen: false);
        final recomended =
            Provider.of<RecomendedServices>(context, listen: false);
        final updateProvider =
            Provider.of<UpdateProvider>(context, listen: false);
        await Future.wait<void>([
          addressProvider.updateLocationData(context),
          userProvider.fetchBanners(),
          userProvider.fetchCategory(),
          userProvider.fetchProfessionalSkills(),
          recomended.RecomenededUpdate(),
          userProvider.chatListFun(),
          // userProvider.fetchDataVideo(),
          updateProvider.checkForUpdate(playStore, AppStoreLink),
        ]);
      } catch (e) {}
    });
  }

  @override
  void dispose() {
    autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshPage() async {
    HapticFeedback.heavyImpact();
    _initData();
    _initDataHome();
  }

  @override
  Widget build(BuildContext context) {
    final userprofile = context.watch<UserProvider>();
    final user = userprofile.user;
    return Container(
      decoration: BoxDecoration(
          // gradient: LinearGradient(
          //   colors: [
          //     Colors.green.shade300,
          //     Colors.green.shade200,
          //     Colors.green.shade100,
          //     Colors.green.shade50,
          //     Colors.green.shade50,
          //   ],
          //   begin: Alignment.topCenter,
          //   end: Alignment.bottomCenter,
          // ),
          color: Colors.white),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          CustomColor.hometopBars,
                          CustomColor.hometopBars,
                          CustomColor.hometopBars,
                          Colors.green.shade600,
                          Colors.green.shade600,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center, // ✅ left align
                        children: [
                          SizedBox(
                            height: 40,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => Get.toNamed(Routes.location),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment
                                        .center, // ✅ icon aur text center aligned
                                    children: [
                                      SrankIcon(color: Colors.white,),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center, // ✅ text bhi center ho gaya
                                        children: [
                                          SranKText(
                                            maxLines: 1,
                                            TxtName:
                                                '${'Current'.tr} ${'location'.tr}',
                                            Txtfontweight: FontWeight.bold,
                                            Txtsize: 12,
                                            TxtColor: Colors.white,
                                            textlength: 40,
                                          ),
                                          Consumer<AddressProvider>(
                                            builder: (context, home, child) {
                                              return SranKText(
                                                TxtName: getFormattedAddress(
                                                    home.placemark),
                                                Txtfontweight: FontWeight.w500,
                                                Txtsize: 11,
                                                TxtColor: Colors.white,
                                                textlength: 100,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 9.0),
                                child: GestureDetector(
                                  onTap: () => Get.toNamed(Routes.refer,
                                      arguments: {'/user': user}),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      if (user != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.amber.shade100,
                                            border: Border.all(
                                                color: Colors.amber.shade400),
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 4,
                                                offset: Offset(2, 2),
                                              )
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Image.asset(
                                                'assets/images/dollar.png',
                                                width: 20,
                                                height: 20,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                user.referPoints,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        Iconsax.notification5,
                                        color: Colors.white,
                                        size: 34,
                                      ).onTap(() =>
                                          Get.toNamed(Routes.notification)),
                                      const SizedBox(width: 10),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          buildWeatherBar()
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Consumer<UpdateBannerProvider>(
                    builder: (context, bannerProvider, child) {
                      return CustomMaterialIndicator(
                        onRefresh: _refreshPage,
                        backgroundColor: Colors.white,
                        indicatorBuilder: (context, controller) {
                          return Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: CircularProgressIndicator(
                              color: Colors.redAccent,
                              value: controller.state.isLoading
                                  ? null
                                  : math.min(controller.value, 1.0),
                            ),
                          );
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment
                                .start,
                            children: [
                              const SizedBox(height: 8),
                              if (bannerProvider.showBanner)
                                Consumer<UpdateProvider>(
                                  builder: (context, update, child) {
                                    if (update.isUpdateAvailable) {
                                      return updateBanner(
                                        context: context,
                                        onUpdatePressed: () =>
                                            UrlHelper.openUrl(
                                          context,
                                          Platform.isIOS
                                              ? AppStore
                                              : playStoreLink,
                                        ),
                                        onClose: () =>
                                            bannerProvider.hideBanner(),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              _bannerTopShow(context),
                              _category(context),
                              _homeServices(context),
                              _ourServices(context, userprofile),
                              _AdsetBanneer(context),
                              _highlight(context, userprofile),
                              _helpsAndReferEarn(context, userprofile),
                              _dailyNeeds(context),
                              const SizedBox(height: 10),
                              _bannerMiddleShow(context),
                              horizontalGradientCardList(),
                              _recomended(context),
                              Padding(
                                padding: const EdgeInsets.only(left: 8,top: 8),
                                child:SranKText(
                                  TxtName: "${'popularBrands'.tr} ",
                                  textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
                                ),),
                              const SizedBox(height: 10),
                              _bannerBottomShow(context),
                              const SizedBox(height: 10),
                              if (userprofile.user != null)
                                _referContainer(context, userprofile.user),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget buildWeatherBar() {
    final weather = context.watch<AddressProvider>().weather;
    final bool hasWeather = weather != null;

    String? animationAsset;
    double? temp;
    double? wind;

    if (hasWeather) {
      final current = weather.currentWeather;
      temp = current.temperature;
      wind = current.windSpeed;
      final DateTime now = DateTime.parse(current.time);

      final bool isDayTime = now.hour >= 5 && now.hour < 18;
      final bool isRain = wind > 15;

      animationAsset = isRain
          ? 'assets/lottie/rainy.json'
          : (isDayTime ? 'assets/lottie/day.json' : 'assets/lottie/night.json');
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          // 🟦 Only show weather info if available
          if (hasWeather) ...[
            SizedBox(
              height: 30,
              width: 35,
              child: Lottie.asset(animationAsset!,
                  repeat: true, fit: BoxFit.cover),
            ),
            const SizedBox(width: 5),
            SranKText(
              TxtName:
              "${temp!.toStringAsFixed(1)}°C | 💨${wind!.toStringAsFixed(1)} km/h",
              textStyle: AppFonts.poppins(
                  size: 13, color: Colors.white, weight: FontWeight.w500),
            ),
            const SizedBox(width: 5),
          ],

          // 🔍 Always show search bar
          Expanded(
            child: GestureDetector(
              onTap: () => Get.toNamed(Routes.searchScreen),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.25),
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.25),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(-2, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 22,
                        child: bannerTextShow(
                          context,
                          homeSearchData,
                          Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 28,
                      width: 28,
                      child: Lottie.asset('assets/lottie/search.json'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _AdsetBanneer(BuildContext context) {
    final isLoggedIn = UserRepository.getSUID() != null;
    return SizedBox(
      height: 80,
      child: GestureDetector(
        onTap: () {
          if (!isLoggedIn) {
            Get.toNamed(Routes.login);
            return;
          }
          Get.toNamed(Routes.adsetHome);
        },
        child: bannerTextShowOnHome(
          bottomimageSize: 4,
          rightimageSize: 0,
          context: context,
          title: 'Want to Promote Your Brand?',
          subtitle:
              'Advertise here with digital banner at your district level\n & reach more people.',
          imageUrl: 'assets/lottie/Ads.json',
        ),
      ),
    );
  }

  Widget _helpsAndReferEarn(BuildContext context, UserProvider userProvider) {
    final bool isLoggedIn = UserRepository.getSUID() != null;

    final List<Map<String, dynamic>> bannerData = [
      {
        'title': 'Help & Support (24x7)',
        'subtitle': 'Get assistance for your queries and feedback.',
        'imageUrl': 'assets/lottie/supportcall.json',
        'backgroundColor': const Color(0xFF263238),
        'bottomImageSize': 3.0,
        'rightImageSize': 0.0,
        'imageSize': 70.0,
        'onTap': () {
          if (!isLoggedIn) {
            Get.toNamed(Routes.login);
            return;
          }
          Get.toNamed(Routes.supportCenter);
        },
      },
      {
        'title': 'Refer & Earn',
        'subtitle': 'Invite friends and earn exciting rewards!',
        'imageUrl': 'assets/lottie/Animation - 1748340266077.json',
        'backgroundColor': const Color(0xFF1B1F32),
        'bottomImageSize': 10.0,
        'rightImageSize': 10.0,
        'imageSize': 90.0,
        'onTap': () {
          if (!isLoggedIn) {
            Get.toNamed(Routes.login);
            return;
          }
          Get.toNamed(Routes.refer, arguments: {'/user': userProvider.user});
        },
      },
    ];

    return CarouselSlider(
      items: bannerData.map((data) {
        return GestureDetector(
          onTap: data['onTap'],
          child: bannerTextShowOnHome(
            bottomimageSize: data['bottomImageSize'],
            rightimageSize: data['rightImageSize'],
            imageSize: data['imageSize'],
            context: context,
            backgroundColor: data['backgroundColor'],
            title: data['title'],
            subtitle: data['subtitle'],
            imageUrl: data['imageUrl'],
          ),
        );
      }).toList(),
      options: CarouselOptions(
        height: 80,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 2),
        autoPlayAnimationDuration: const Duration(milliseconds: 600),
        enlargeCenterPage: true,
        viewportFraction: 1,
        enableInfiniteScroll: true,
        scrollDirection: Axis.horizontal,
      ),
    );
  }

  Widget _highlight(BuildContext context, UserProvider userProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, left: 8,top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SranKText(
                TxtName: "${'Highlights'.tr} ",
                textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            freeHalfToolsCard(
              header: 'Press & Media',
              tittle: 'Top News',
              imageUrl: 'assets/news-politics.png',
              onTap: () {
                final subCategoryProvider =
                    Provider.of<SubCategory>(context, listen: false);
                final List<Category> filteredList =
                    subCategoryProvider.subCategoryFilterFun('62');
                final Category? category = userProvider.getCategoryById('62');

                if (category == null) return; // safeguard null

                if (filteredList.isNotEmpty) {
                  Get.toNamed(
                    Routes.subViewAll,
                    arguments: {
                      'category': filteredList,
                      'data': category,
                      'message': category.categoryName,
                    },
                  );
                } else {
                  Get.toNamed(
                    Routes.servicesPage,
                    arguments: {
                      'category': category,
                    },
                  );
                }
              },
              gradient: LinearGradient(
                colors: gradientColors[19],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            freeHalfToolsCard(
              header: 'Celebrity',
              tittle: 'Top Stars',
              imageUrl: 'assets/celebrity.png',
              onTap: () {
                final subCategoryProvider =
                    Provider.of<SubCategory>(context, listen: false);
                final List<Category> filteredList =
                    subCategoryProvider.subCategoryFilterFun('174');
                final Category? category = userProvider.getCategoryById('174');

                if (category == null) return; // safeguard null

                if (filteredList.isNotEmpty) {
                  Get.toNamed(
                    Routes.subViewAll,
                    arguments: {
                      'category': filteredList,
                      'data': category,
                      'message': category.categoryName,
                    },
                  );
                } else {
                  Get.toNamed(
                    Routes.servicesPage,
                    arguments: {
                      'category': category,
                    },
                  );
                }
              },
              gradient: LinearGradient(
                colors: gradientColors[9],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            freeHalfToolsCard(
              header: 'Influencer',
              tittle: 'Top Creators',
              imageUrl: 'assets/influencer.png',
              onTap: () {
                final subCategoryProvider =
                    Provider.of<SubCategory>(context, listen: false);
                final List<Category> filteredList =
                    subCategoryProvider.subCategoryFilterFun('602');
                final Category? category = userProvider.getCategoryById('602');

                if (category == null) return;

                if (filteredList.isNotEmpty) {
                  Get.toNamed(
                    Routes.subViewAll,
                    arguments: {
                      'category': filteredList,
                      'data': category,
                      'message': category.categoryName,
                    },
                  );
                } else {
                  Get.toNamed(
                    Routes.servicesPage,
                    arguments: {
                      'category': category,
                    },
                  );
                }
              },
              gradient: LinearGradient(
                colors: gradientColors[4],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            freeHalfToolsCard(
              header: 'Emergency Number',
              tittle: 'Quick Call',
              imageUrl: 'assets/siren.png',
              onTap: () {
                final subCategoryProvider =
                    Provider.of<SubCategory>(context, listen: false);
                final List<Category> filteredList =
                    subCategoryProvider.subCategoryFilterFun('284');
                final Category? category = userProvider.getCategoryById('284');

                if (category == null) return; // safeguard null

                if (filteredList.isNotEmpty) {
                  Get.toNamed(
                    Routes.subViewAll,
                    arguments: {
                      'category': filteredList,
                      'data': category,
                      'message': category.categoryName,
                    },
                  );
                } else {
                  Get.toNamed(
                    Routes.servicesPage,
                    arguments: {
                      'category': category,
                    },
                  );
                }
              },
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFF6B6B), // red-orange
                  Color(0xFFCD9D9D), // deep red
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget updateBanner({
    required BuildContext context,
    required VoidCallback onUpdatePressed,
    required VoidCallback onClose,
  }) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8, right: 8, left: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                  height: 60,
                  child: Lottie.asset(
                      'assets/lottie/Animation - 1747652249812.json')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Update Available",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Get the latest version now.",
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              ModernButton(
                text: 'Update',
                onPressed: onUpdatePressed,
                color: Colors.green.shade700,
              )
            ],
          ),
        ),
        Positioned(
          top: -10,
          right: 0,
          child: GestureDetector(
            onTap: onClose,
            child: modernCloseIcon(),
          ),
        ),
      ],
    );
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify', value);
  }

  Widget transferIcon(String iconUrl, String label) {
    return Container(
      width: 120,
      height: 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CachedImage(
            imageUrl: iconUrl,
            width: 60,
            height: 60,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 16),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }



  _category(BuildContext context) {
    final category = Provider.of<UserProvider>(context).category;
    if (category.isEmpty) {
      return const Center(child: CategorySkleton());
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = (screenWidth - 100) / 3; // 4 items per screen width

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        decoration: servicesDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SranKText(
                    TxtName:
                    "${'businessCategory'.tr} ${category.length.toString()}",
                    Txtsize: 14,
                    Txtfontweight: FontWeight.bold,
                  ),
                  // View All Button
                  Center(
                    child: Container(
                      height: 30,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Get.toNamed('/viewAll', arguments: {
                            'category': category,
                            'message': 'businessCategory'.tr,
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'viewAll'.tr,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: itemWidth , // box height
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 12,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 6),
                itemBuilder: (context, index) {
                  return Container(
                    width: itemWidth,
                    child: InkWell(
                      onTap: () {
                        final recomended =
                        Provider.of<RecomendedServices>(context, listen: false);
                        final subCategory =
                        Provider.of<SubCategory>(context, listen: false);

                        recomended.RecomendedListCheck(category[index]);
                        var list =
                        subCategory.subCategoryFilterFun(category[index].id);

                        if (list.isNotEmpty) {
                          Get.toNamed(Routes.subViewAll, arguments: {
                            'category': list,
                            'data': category[index],
                            'message': '${category[index].categoryName}',
                          });
                        } else {
                          Get.toNamed(Routes.servicesPage, arguments: {
                            'category': category[index],
                          });
                        }
                      },
                      child: homeShowContainer(category[index]),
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


  _homeServices(BuildContext  context) {
    final professionalSkills =
        Provider.of<UserProvider>(context).professionalSkills;
    if (professionalSkills.isEmpty) {
      return Center(child: CategorySkleton());
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = (screenWidth - 100) / 3; // 4 items per screen width

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        decoration: servicesDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SranKText(
                    TxtName:
                    "${'homeServices'.tr} ${professionalSkills.length.toString()}",
                    Txtsize: 14,
                    Txtfontweight: FontWeight.bold,
                  ),
                  // View All Button
                  Center(
                    child: Container(
                      height: 30,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Get.toNamed('/viewAll', arguments: {
                            'category': professionalSkills,
                            'message': 'homeServices'.tr,
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'viewAll'.tr,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ✅ Horizontally scrollable category row
            SizedBox(
              height: itemWidth , // box height
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 12,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 6),
                itemBuilder: (context, index) {
                  return Container(
                    width: itemWidth,
                    child: InkWell(
                      onTap: () {
                        final recomended =
                        Provider.of<RecomendedServices>(context, listen: false);
                        final subCategory =
                        Provider.of<SubCategory>(context, listen: false);

                        recomended.RecomendedListCheck(professionalSkills[index]);
                        var list =
                        subCategory.subCategoryFilterFun(professionalSkills[index].id);

                        if (list.isNotEmpty) {
                          Get.toNamed(Routes.subViewAll, arguments: {
                            'category': list,
                            'data': professionalSkills[index],
                            'message': '${professionalSkills[index].categoryName}',
                          });
                        } else {
                          Get.toNamed(Routes.servicesPage, arguments: {
                            'category': professionalSkills[index],
                          });
                        }
                      },
                      child: homeShowContainer(professionalSkills[index]),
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





  Column _ourServices(BuildContext context, UserProvider userProvider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, left: 8,top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SranKText(
                TxtName: "${'Our Services'.tr} ",
                textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        _uniqTools1(userProvider),
        _uniqTools2(userProvider),
      ],
    );
  }

  Widget _uniqTools1(UserProvider userProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: freeToolsCard(
                gradientColors: gradientColors[4],
                header: 'List Your Business',
                about:
                    "List your business for B2B, B2C, traders, Manufacturer & Services Provider.", // shorter about
                tittle: 'Listing FREE', // new 2-word tag
                imageUrl: 'assets/lottie/Company.json',
                right: 7,
                bottom: 6,
                onTap: () {
                  if (UserRepository.getSUID() == null) {
                    Get.toNamed(Routes.login);
                    return;
                  }
                  onSheetShowContents(
                      context,
                      _addBusinessInform(
                          heading: 'Are you at business location?',
                          about: 'areYouBusinessLocation',
                          image: 'assets/lottie/LocationStore.json'));
                },
              ),
            ),
            Expanded(
              child: freeToolsCard(
                header: 'Digital Poster',
                about: "growth-services".tr, // shorter
                tittle: 'Instant Design', // new tag
                imageUrl: 'assets/lottie/Content Manager.json',
                right: -1,
                gradientColors: gradientColors[9],
                onTap: () {
                  if (UserRepository.getSUID() == null) {
                    Get.toNamed(Routes.login);
                    return;
                  }
                  Get.toNamed(Routes.digitalPoster);
                },
              ),
            ),

          ],
        ),
      ],
    );
  }



  Widget _uniqTools2(UserProvider userProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: freeToolsCard(
                  header: 'Human Resources',
                  about: "Connect job seekers with employers.", // shorter
                  tittle: 'Instant Apply', // new tag
                  imageUrl: 'assets/lottie/HRMS.json',
                  gradientColors: gradientColors[0],
                  width: 70,
                  onTap: () {
                    if (UserRepository.getSUID() == null) {
                      Get.toNamed(Routes.login);
                      return;
                    }
                    if (userProvider.hasBusiness) {
                      Get.toNamed(Routes.jobHiring);
                    } else {
                      Get.toNamed(Routes.humanResource);
                    }
                  },
                )),
            Expanded(
              child: freeToolsCard(
                bottom: 25,
                right: 15,
                header: 'Digital Visiting Card',
                about: "Design visiting cards fast and easily.", // shorter
                tittle: 'Instant Use', // new tag
                imageUrl: 'assets/lottie/contact card.json',
                width: 80,
                gradientColors: gradientColors[2],
                onTap: () {
                  if (UserRepository.getSUID() == null) {
                    Get.toNamed(Routes.login);
                    return;
                  }
                  Get.toNamed(Routes.digitVisitingCard);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }


  Widget _addBusinessInform({
    required String heading,
    required String about,
    required String image,
    bool buttonShow=true
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          heading.tr,
          textAlign: TextAlign.center,
          style: AppFonts.roboto(size: 28).copyWith(
            fontWeight: FontWeight.bold,color:  buttonShow ? Colors.green.shade500:Colors.red,
          ),
        ),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(

                about.tr,
                style: AppFonts.firaSans(size: 16).copyWith(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AspectRatio(
                aspectRatio: 1,
                child: Lottie.asset(
                  image,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10,),
        if(buttonShow)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SrankButton(
                width: 100,
                text: 'No',
                onPressed: () {
                  Navigator.of(context).pop();
                  onSheetShowContents(
                      context,
                      _addBusinessInform(
                          buttonShow: false,
                          heading: 'Ohh! Sorry',
                          about: 'Please Move to Your Business Location then Continue!',
                          image: 'assets/lottie/WalkOnStores.json'));
                },
                backColor: Colors.red,
              ),
              SrankButton(
                width: 150,
                text: 'Yes',
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.toNamed(Routes.addBusinessDetails);
                },
              )
            ],
          ),
        if(!buttonShow)
          SrankButton(
            width: 200,
            text: 'okay',
            onPressed: () {
              Navigator.of(context).pop();
            },
          )
      ],
    );
  }


  SingleChildRenderObjectWidget _dailyNeeds(BuildContext context) {
    List<Category> categories = convertPopularItemsToCategories(popularItem);
    if (categories.isEmpty) {
      return Center(child: CategorySkleton());
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = (screenWidth - 100) / 3; // 4 items per screen width

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        decoration: servicesDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SranKText(
                    TxtName:
                    "${'dailyNeeds'.tr} ${categories.length.toString()}",
                    Txtsize: 14,
                    Txtfontweight: FontWeight.bold,
                  ),
                  // View All Button
                  Center(
                    child: Container(
                      height: 30,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Get.toNamed('/viewAll', arguments: {
                            'category': categories,
                            'message': 'dailyNeeds'.tr,
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'viewAll'.tr,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ✅ Horizontally scrollable category row
            SizedBox(
              height: itemWidth , // box height
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 8,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 6),
                itemBuilder: (context, index) {
                  return Container(
                    width: itemWidth,
                    child: InkWell(
                      onTap: () {
                        final recomended =
                        Provider.of<RecomendedServices>(context, listen: false);
                        final subCategory =
                        Provider.of<SubCategory>(context, listen: false);

                        recomended.RecomendedListCheck(categories[index]);
                        var list =
                        subCategory.subCategoryFilterFun(categories[index].id);

                        if (list.isNotEmpty) {
                          Get.toNamed('/subViewAll', arguments: {
                            'category': list,
                            'data': categories[index],
                            'message': '${categories[index].categoryName}',
                          });
                        } else {
                          Get.toNamed('/servicesPage', arguments: {
                            'category': categories[index],
                          });
                        }
                      },
                      child: homeShowContainer(categories[index]),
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

  Widget _bannerTopShow(BuildContext context) {
    final imageUrls = Provider.of<UserProvider>(context).purchaseTopBanners;

    if (imageUrls.isEmpty) {
      return Center(child: BannerSkleton());
    }
    return bannerTopShow(imageUrls);
  }

  Widget _bannerMiddleShow(BuildContext context) {
    final imageUrls = Provider.of<UserProvider>(context).purchaseMiddleBanners;
    if (imageUrls.isEmpty) {
      return Center(child: BannerSkleton());
    }

    return bannerMiddleShow(imageUrls);
  }

  Widget _bannerBottomShow(BuildContext context) {
    final imageUrls = Provider.of<UserProvider>(context).purchaseBottomBanners;

    if (imageUrls.isEmpty) {
      return Center(child: BannerSkleton());
    }

    return bannerBottomShow(imageUrls);
  }

  Widget horizontalGradientCardList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SranKText(
                TxtName: "${'exploreMore'.tr} ",
                textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        SizedBox(
          height: 140,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            itemCount: serviceList.length,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            itemBuilder: (context, index) {
              final item = serviceList[index];
              return GestureDetector(
                onTap: () {
                  switch (index) {
                    case 0:
                      navigateToCategoryPage(context, '3');
                      break;
                    case 1:
                      navigateToCategoryPage(context, '161');
                      break;
                    case 2:
                      navigateToCategoryPage(context, '11');
                      break;
                    case 3:
                      navigateToCategoryPage(context, '311');
                      break;
                    case 4:
                      navigateToCategoryPage(context, '188');
                      break;
                    case 5:
                      navigateToCategoryPage(context, '303');
                      break;
                    default:
                  }
                },
                child: gradientServiceCard(item),
              );
            },
          ),
        ),
      ],
    );
  }

  void navigateToCategoryPage(BuildContext context, String categoryId) {
    final subCategoryProvider =
        Provider.of<SubCategory>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final list = subCategoryProvider.subCategoryFilterFun(categoryId);
    final category = userProvider.getCategoryById(categoryId);

    if (category == null) {
      return;
    }

    if (list.isNotEmpty) {
      Get.toNamed(Routes.subViewAll, arguments: {
        'category': list,
        'data': category,
      });
    } else {
      Get.toNamed(Routes.servicesPage, arguments: {
        'category': category,
      });
    }
  }

  SingleChildRenderObjectWidget _recomended(BuildContext context) {
    final recomended =
        Provider.of<RecomendedServices>(context).recomendedServices;
    if (recomended.isEmpty) {
      return Center(child: Container());
    }




    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Container(
        margin: EdgeInsets.only(top: 6),
        decoration: servicesDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SranKText(
                    TxtName: 'recentVisit'.tr,
                    Txtsize: 14,
                    Txtfontweight: FontWeight.bold,
                    textlength: 100,
                  ),
                  // View All Button
                  Center(
                    child: Container(
                      height: 30, // Button height
                      width: 100, // Button width
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(20), // Rounded corners
                      ),
                      child: TextButton(
                        onPressed: () {
                          Get.toNamed(Routes.viewAll, arguments: {
                            'category':
                                recomended, // Assuming category is a list of Category objects
                            'message':
                                'recentVisit'.tr, // Your string message
                          });
                        },
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.end, // Center content
                          children: [
                            Text(
                              'viewAll'.tr,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            GridView.builder(
              padding: EdgeInsets.all(4),
              itemCount: recomended.length >= 4 ? 4 : recomended.length,
              shrinkWrap: true, // Ensures GridView doesn't take up all space
              physics: NeverScrollableScrollPhysics(),
              // scrollDirection: A,// Prevent scroll in GridView
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, // Number of columns
                crossAxisSpacing: 5.0, // Spacing between items
                mainAxisSpacing: 5.0, // Spacing between items vertically
                childAspectRatio: 1.0, // Aspect ratio of each item
              ),
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    var list = Provider.of<SubCategory>(context, listen: false)
                        .subCategoryFilterFun(recomended[index].id);
                    if (list.isNotEmpty) {
                      Get.toNamed(Routes.subViewAll, arguments: {
                        'category':
                            list, // Assuming category is a list of Category objects
                        'data': recomended[index], // Your string message
                      });
                    } else {
                      Get.toNamed(Routes.servicesPage, arguments: {
                        'category': recomended[index],
                      });
                    }
                  },
                  child: Container(child: homeShowContainer(recomended[index])),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _referContainer(BuildContext context, user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.shade50,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                children: [
                  SizedBox(
                      height: 200,
                      child: Lottie.asset('assets/lottie/Animation - 1748340266077.json')),
                  goToSite(context),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Refer & Earn!",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    const Text(
                      "Invite your friends,family,others and earn rewards.",
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Row(
                      children: [
                        SranKText(TxtName: '${user.referCode}'.toUpperCase()),
                        SrankIcon(
                          icon: Icons.share,
                        ).onTap(() {
                          ReferHelper.shareRefer(context, "share",
                              '${user.referCode}'.toUpperCase());
                        })
                      ],
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    Wrap(
                      spacing: 8,
                      children:
                          _buildSocialIcons('${user.referCode}'.toUpperCase()),
                    ),
                  ],
                ),
              )
            ],
          ),
          SizedBox(
            height: 40,
          )
        ],
      ),
    );
  }

  List<Widget> _buildSocialIcons(String referCode) {
    final List<Widget> icons = [];

    icons.add(_socialIcon(FontAwesomeIcons.facebookF, 'facebook', referCode));

    icons.add(_socialIcon(FontAwesomeIcons.message, 'sms', referCode));

    icons.add(_socialIcon(FontAwesomeIcons.whatsapp, 'whatsapp', referCode));

    return icons;
  }

  Widget _socialIcon(IconData icon, String platform, String referCode) {
    return GestureDetector(
      onTap: () => ReferHelper.shareRefer(context, platform, referCode),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(),
        child: Icon(
          icon,
          color: _getPlatformColor(platform),
          size: 25,
        ),
      ),
    );
  }

  Color _getPlatformColor(String platform) {
    switch (platform) {
      case 'facebook':
        return Color(0xFF3b5998);
      case 'message':
        return Color(0xFF7A6B74);
      case 'whatsapp':
        return Color(0xFF25D366);
      default:
        return Colors.black;
    }
  }
}
