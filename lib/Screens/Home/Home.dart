import 'dart:async';
import 'package:flutter/foundation.dart' hide Category;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/Constant/AppFonts.dart';
import 'package:srankbazaar/Constant/ConstantString.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../../Constant/ConstList.dart';
import '../../CustomHelperClass/CustomWidget.dart';
import '../../CustomHelperClass/DecorationFuntion.dart';
import '../../CustomWidget/BottomSheets.dart';

import '../../CustomWidget/SrankContainer.dart';
import '../../Model/Dynamic/Category.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../Skleton/BannerSkleton.dart';

import 'package:srankbazaar/bittudev.dart';
import '../BusinessHome/WantToStartBusinessScreen.dart';
import '../Government_Support/government_support_screen.dart';
import '../ReferCoin/BackEnd/ReferHelper.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool isDarkMode = false;
  final ScrollController _scrollController = ScrollController();
  int currentIndex = 0;
  Timer? autoScrollTimer;
  final ValueNotifier<double> _sheetPositionNotifier =
      ValueNotifier<double>(0.18);
  final ValueNotifier<bool> _isSheetExpandedNotifier =
      ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();

    _initDataHome();
    autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted || !_scrollController.hasClients) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
      if (context.read<BottomNavBarProvider>().selectedIndex != 0) return;
      if (serviceList.isEmpty) return;
      currentIndex += 2;
      if (currentIndex >= serviceList.length) {
        currentIndex = 0;
      }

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
        if (!mounted) return;
        final userProvider = context.read<UserProvider>();
        final subCategoryProvider = context.read<SubCategory>();
        final addressProvider = context.read<AddressProvider>();
        if (addressProvider.placemark == null && !addressProvider.isLoading) {
          unawaited(
            addressProvider.updateLocationData(
              context,
              requestPermissionIfDenied: false,
            ),
          );
        } else if (addressProvider.weather == null) {
          unawaited(
            addressProvider.fetchWeather(
              addressProvider.latitude,
              addressProvider.longitude,
            ),
          );
        }
        Future<void> safeCall(Future<void> future) =>
            future.catchError((Object e) {
              if (kDebugMode) {
                debugPrint('Home init optional call failed: $e');
              }
            });

        await Future.wait<void>([
          safeCall(
            userProvider
                .fetchUserData()
                .then((_) => userProvider.initFCMToken()),
          ),
          safeCall(userProvider.fetchBanners()),
          safeCall(userProvider.fetchBusinessList()),
          safeCall(subCategoryProvider.fetchCategory()),
          safeCall(userProvider.fetchCategoryWise()),
        ]);
      });
    });
  }

  @override
  void dispose() {
    autoScrollTimer?.cancel();
    _scrollController.dispose();
    _sheetPositionNotifier.dispose();
    _isSheetExpandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);

    double searchHeight = 50;
    double initialSearchTop = padding.top + 34; // Stuck right under Row 1
    double finalSearchTop = padding.top + 4;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: Stack(
          children: [
            /// ================= TOP BACKGROUND (STATIC) =================
            SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: size.height,
                ),
                child: _buildBackground(context, size),
              ),
            ),

            /// ================= DRAGGABLE SHEET =================
            NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                final extent = notification.extent;
                if ((_sheetPositionNotifier.value - extent).abs() > 0.002) {
                  _sheetPositionNotifier.value = extent;
                }
                final expanded = extent > 0.8;
                if (_isSheetExpandedNotifier.value != expanded) {
                  _isSheetExpandedNotifier.value = expanded;
                }
                return true;
              },
              child: DraggableScrollableSheet(
                initialChildSize: 0.18,
                minChildSize: 0.18,
                maxChildSize: 1.0,
                snap: true,
                snapSizes: const [0.18, 1.0],
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: CustomScrollView(
                      controller: scrollController,
                      physics: const ClampingScrollPhysics(),
                      slivers: [
                        /// DRAG HANDLE
                        SliverToBoxAdapter(
                          child: Center(
                            child: Container(
                              margin: EdgeInsets.only(
                                top: size.height * 0.015,
                                bottom: size.height * 0.012,
                              ),
                              width: size.width * 0.1,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _isSheetExpandedNotifier,
                            builder: (context, expanded, _) {
                              return expanded
                                  ? SizedBox(height: searchHeight + 20)
                                  : const SizedBox.shrink();
                            },
                          ),
                        ),

                        /// MAIN CONTENT
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              _listYourBusinessBanner(),
                              _wantToStartBusiness(),
                              _governmentSchemesCard(),
                              _category(context),
                              _ourServices(context),
                              _AdsetBanneer(context),
                              _highlight(context),
                              _helpsAndReferEarn(context),
                              _dailyNeeds(context),
                              _bannerMiddleShow(context),
                              horizontalGradientCardList(),
                              _recomended(context),
                              _bannerBottomShow(context),
                              _referContainer(context),
                              SizedBox(height: size.height * 0.12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            /// ================= DYNAMIC APPBAR =================
            ValueListenableBuilder<double>(
              valueListenable: _sheetPositionNotifier,
              builder: (context, sheetPosition, _) {
                final double progress =
                    ((sheetPosition - 0.18) / (0.8 - 0.18)).clamp(0.0, 1.0);
                if (progress <= 0.5) return const SizedBox.shrink();
                return Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: padding.top + searchHeight + 12,
                  child: Container(
                    color: const Color(-13994450).withValues(alpha: progress),
                  ),
                );
              },
            ),

            /// ================= SEARCH BAR & WEATHER =================
            ValueListenableBuilder<double>(
              valueListenable: _sheetPositionNotifier,
              builder: (context, sheetPosition, child) {
                final double progress =
                    ((sheetPosition - 0.18) / (0.8 - 0.18)).clamp(0.0, 1.0);
                final double currentSearchTop = initialSearchTop +
                    (finalSearchTop - initialSearchTop) * progress;
                return Positioned(
                  top: currentSearchTop,
                  left: 8,
                  right: 8,
                  height: searchHeight,
                  child: Row(
                    children: [
                      Expanded(
                        child: Material(
                          elevation: progress > 0.8 ? 5 : 3,
                          shadowColor: Colors.black12,
                          borderRadius: BorderRadius.circular(14),
                          child: child,
                        ),
                      ),
                      if (progress < 0.5) ...[
                        const SizedBox(width: 10),
                        _weatherWidget(),
                      ],
                    ],
                  ),
                );
              },
              child: _searchBar(size),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(BuildContext context, Size size) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 25),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
            gradient: LinearGradient(
              colors: [
                CustomColor.hometopBars,
                CustomColor.hometopBars,
                Colors.green.shade600,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isSheetExpandedNotifier,
            builder: (context, isExpanded, child) {
              return AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isExpanded ? 0 : 1,
                child: child,
              );
            },
            child: Column(
              children: [
                SizedBox(height: size.height * 0.040),

                /// ROW 1: LOCATION, REFER, NOTIFICATION
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.035),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Get.toNamed(Routes.location),
                          child: Row(
                            children: [
                              const Icon(Iconsax.location5,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Consumer<AddressProvider>(
                                  builder: (context, home, child) {
                                    return SranKText(
                                      TxtName:
                                          getFormattedAddress(home.placemark),
                                      Txtfontweight: FontWeight.w500,
                                      Txtsize: size.width * 0.03,
                                      TxtColor: Colors.white,
                                      textlength: 100,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Selector<UserProvider, String?>(
                            selector: (_, p) => p.user?.referPoints,
                            builder: (context, referPoints, _) {
                              if (referPoints == null) {
                                return const SizedBox.shrink();
                              }
                              return GestureDetector(
                                onTap: () => Get.toNamed(Routes.refer,
                                    arguments: {
                                      '/user': context.read<UserProvider>().user
                                    }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        'assets/images/dollar.png',
                                        width: 18,
                                        height: 18,
                                        cacheWidth: 54,
                                        cacheHeight: 54,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        referPoints,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Iconsax.notification5,
                            color: Colors.white,
                            size: 28,
                          ).onTap(() => Get.toNamed(Routes.notification)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2), // Tighter gap

                /// ROW 2 PLACEHOLDER (Search Bar & Weather float here)
                const SizedBox(height: 50),

                const SizedBox(height: 2), // Compact area below 2nd row
              ],
            ),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _isSheetExpandedNotifier,
          builder: (context, isExpanded, child) {
            return AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isExpanded ? 0 : 1,
              child: child,
            );
          },
          child: Column(
            children: [
              const SizedBox(height: 10),
              _bannerTopShow(context),
              const SizedBox(height: 10),
              _homeServices(context, size),
            ],
          ),
        ),
      ],
    );
  }

  Widget _weatherWidget() {
    return Selector<AddressProvider, dynamic>(
      selector: (_, p) => p.weather,
      builder: (context, weather, _) {
        if (weather == null) return const SizedBox.shrink();

        final current = weather.currentWeather;
        final double temp = current.temperature;
        final int code = current.weatherCode;
        final bool isDayTime = current.isDay == 1;
        // WMO weather codes for drizzle (51-57), rain (61-67), showers (80-82), thunderstorm (95-99)
        final bool isRain = (code >= 51 && code <= 67) ||
            (code >= 80 && code <= 82) ||
            (code >= 95 && code <= 99);

        final String animationAsset = isRain
            ? 'assets/lottie/rainy.json'
            : (isDayTime
                ? 'assets/lottie/day.json'
                : 'assets/lottie/night.json');

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: SizedBox(
                height: 25,
                width: 30,
                child: Lottie.asset(animationAsset,
                    repeat: true, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 4),
            SranKText(
              TxtName: "${temp.toStringAsFixed(0)}°C",
              textStyle: AppFonts.poppins(
                  size: 13, color: Colors.white, weight: FontWeight.w600),
            ),
          ],
        );
      },
    );
  }

  Widget _searchBar(Size size) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.searchScreen),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.03, vertical: size.height * 0.01),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search,
              color: Colors.black,
              size: 28,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: SizedBox(
                height: 32,
                child: bannerTextShow(
                  context,
                  homeSearchData,
                  Colors.black54,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listYourBusinessBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Text(
                "List your business",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "Free",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              if (UserRepository.getSUID() == null) {
                Get.toNamed(Routes.login);
                return;
              }
              onSheetShowContents(
                  context,
                  addBusinessInform(
                      context: context,
                      heading: 'business_location'.tr,
                      about: 'areYouBusinessLocation',
                      image: 'assets/lottie/LocationStore.json'));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text(
              "Start Now",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wantToStartBusiness() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Get.to(() => const WantToStartBusinessScreen());
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.teal,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Want To Start Business?",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "→",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 4),
                Text(
                  "Apply Now",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _governmentSchemesCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Get.to(() => const GovernmentSupportScreen());
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.teal,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "Government Schemes & MSMEs",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "»",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 4),
                Text(
                  "Read More",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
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
          title: 'want_to_promote'.tr,
          subtitle: 'advertise_here'.tr,
          imageUrl: 'assets/lottie/Ads.json',
        ),
      ),
    );
  }

  Widget _helpsAndReferEarn(BuildContext context) {
    final bool isLoggedIn = UserRepository.getSUID() != null;

    final List<Map<String, dynamic>> bannerData = [
      {
        'title': 'help_support'.tr,
        'subtitle': 'get_assistance'.tr,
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
        'title': 'refer_earn'.tr,
        'subtitle': 'invite_friends'.tr,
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
          Get.toNamed(Routes.refer,
              arguments: {'/user': context.read<UserProvider>().user});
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

  Widget _highlight(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, left: 8, top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SranKText(
                TxtName: "${'highlights'.tr} ",
                textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: freeHalfToolsCard(
                      header: 'press_media'.tr,
                      tittle: 'top_news'.tr,
                      imageUrl: 'assets/news-politics.png',
                      onTap: () {
                        final subCategoryProvider =
                            Provider.of<SubCategory>(context, listen: false);
                        final List<Category> filteredList =
                            subCategoryProvider.subCategoryFilterFun('62');
                        final Category? category =
                            context.read<UserProvider>().getCategoryById('62');
                        if (category == null) return;
                        if (filteredList.isNotEmpty) {
                          Get.toNamed(
                            Routes.subViewAll,
                            arguments: {
                              'category'.tr: filteredList,
                              'data': category,
                              'message'.tr: category.categoryName,
                            },
                          );
                        } else {
                          Get.toNamed(
                            Routes.servicesPage,
                            arguments: {'category': category},
                          );
                        }
                      },
                      gradient: LinearGradient(
                        colors: gradientColors[19],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: freeHalfToolsCard(
                      header: 'celebrity'.tr,
                      tittle: 'top_stars'.tr,
                      imageUrl: 'assets/celebrity.png',
                      onTap: () {
                        final subCategoryProvider =
                            Provider.of<SubCategory>(context, listen: false);
                        final List<Category> filteredList =
                            subCategoryProvider.subCategoryFilterFun('174');
                        final Category? category =
                            context.read<UserProvider>().getCategoryById('174');
                        if (category == null) return;
                        if (filteredList.isNotEmpty) {
                          Get.toNamed(
                            Routes.subViewAll,
                            arguments: {
                              'category'.tr: filteredList,
                              'data': category,
                              'message'.tr: category.categoryName,
                            },
                          );
                        } else {
                          Get.toNamed(
                            Routes.servicesPage,
                            arguments: {'category': category},
                          );
                        }
                      },
                      gradient: LinearGradient(
                        colors: gradientColors[9],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: freeHalfToolsCard(
                      header: 'influencer'.tr,
                      tittle: 'top_creators'.tr,
                      imageUrl: 'assets/influencer.png',
                      onTap: () {
                        final subCategoryProvider =
                            Provider.of<SubCategory>(context, listen: false);
                        final List<Category> filteredList =
                            subCategoryProvider.subCategoryFilterFun('602');
                        final Category? category =
                            context.read<UserProvider>().getCategoryById('602');
                        if (category == null) return;
                        if (filteredList.isNotEmpty) {
                          Get.toNamed(
                            Routes.subViewAll,
                            arguments: {
                              'category'.tr: filteredList,
                              'data': category,
                              'message'.tr: category.categoryName,
                            },
                          );
                        } else {
                          Get.toNamed(
                            Routes.servicesPage,
                            arguments: {'category': category},
                          );
                        }
                      },
                      gradient: LinearGradient(
                        colors: gradientColors[4],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: freeHalfToolsCard(
                      header: 'emergency_number'.tr,
                      tittle: 'quick_call'.tr,
                      imageUrl: 'assets/siren.png',
                      onTap: () {
                        final subCategoryProvider =
                            Provider.of<SubCategory>(context, listen: false);
                        final List<Category> filteredList =
                            subCategoryProvider.subCategoryFilterFun('284');
                        final Category? category =
                            context.read<UserProvider>().getCategoryById('284');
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
                            arguments: {'category': category},
                          );
                        }
                      },
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF6B6B),
                          Color(0xFFCD9D9D),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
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
            offset: const Offset(2, 2),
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
          const SizedBox(height: 16),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _category(BuildContext context) {
    return Selector<UserProvider, List<Category>>(
      selector: (_, provider) => provider.professionalSkills,
      builder: (context, professionalSkills, _) {
        if (professionalSkills.isEmpty) {
          return const Center(child: CategorySkleton());
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: serviceItemDecoration,
            child: Column(
              children: [
                _sectionHeader(
                  title: "${'homeServices'.tr} ${professionalSkills.length}",
                  onViewAll: () {
                    Get.toNamed('/viewAll', arguments: {
                      'category': professionalSkills,
                      'message': 'homeServices'.tr,
                    });
                  },
                ),
                _horizontalCategoryList(
                  context: context,
                  list: professionalSkills,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _homeServices(BuildContext context, Size size) {
    return Selector<UserProvider, List<Category>>(
      selector: (_, provider) => provider.category,
      builder: (context, categories, _) {
        if (categories.isEmpty) {
          return const Center(child: CategorySkleton());
        }
        final bool hasMore = categories.length > 11;
        final int displayCount = hasMore ? 12 : categories.length;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity! < -200 && hasMore) {
              Get.toNamed('/viewAll', arguments: {
                'category': categories,
                'message': "businessCategory".tr,
              });
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              decoration: serviceItemDecoration,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 0.10,
                  childAspectRatio: 0.82,
                ),
                itemCount: displayCount,
                itemBuilder: (context, index) {
                  if (hasMore && index == 11) {
                    return _showMoreItem(() {
                      Get.toNamed('/viewAll', arguments: {
                        'category': categories,
                        'message': "businessCategory".tr,
                      });
                    });
                  }
                  final category = categories[index];
                  return InkWell(
                    onTap: () => _onCategoryTap(context, category),
                    child: homeShowContainer(category),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _showMoreItem(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.keyboard_arrow_down,
                color: Colors.blue, size: 30),
          ),
          const SizedBox(height: 8),
          const Text(
            "Show More",
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _horizontalCategoryList({
    required BuildContext context,
    required List<Category> list,
  }) {
    final itemWidth = MediaQuery.sizeOf(context).width * 0.28;
    const itemHeight = 115.0;
    return SizedBox(
      height: itemHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemExtent: itemWidth,
        itemCount: list.length > 12 ? 12 : list.length,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 6),
        itemBuilder: (context, index) {
          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _onCategoryTap(context, list[index]),
            child: homeShowContainer(list[index]),
          );
        },
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required VoidCallback onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SranKText(
            TxtName: title,
            Txtsize: 14,
            Txtfontweight: FontWeight.bold,
          ),
          TextButton(
            onPressed: onViewAll,
            child: Text(
              'viewAll'.tr,
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue[900],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onCategoryTap(BuildContext context, Category category) {
    final recomended = Provider.of<RecomendedServices>(context, listen: false);
    final subCategory = Provider.of<SubCategory>(context, listen: false);
    recomended.RecomendedListCheck(category);
    final list = subCategory.subCategoryFilterFun(category.id);
    if (list.isNotEmpty) {
      Get.toNamed(
        Routes.subViewAll,
        arguments: {
          'category': list,
          'data': category,
          'message': category.categoryName,
        },
      );
    } else {
      Get.toNamed(
        Routes.servicesPage,
        arguments: {'category': category},
      );
    }
  }

  Column _ourServices(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, left: 8, top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SranKText(
                TxtName: "${'our_services'.tr} ",
                textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        _uniqTools1(),
        _uniqTools2(),
      ],
    );
  }

  Widget _uniqTools1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: freeToolsCard(
                gradientColors: gradientColors[4],
                header: 'list_your_business'.tr,
                about: "list_your_business_desc".tr,
                tittle: 'listing_free'.tr,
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
                      addBusinessInform(
                          context: context,
                          heading: 'business_location'.tr,
                          about: 'areYouBusinessLocation',
                          image: 'assets/lottie/LocationStore.json'));
                },
              ),
            ),
            Expanded(
              child: freeToolsCard(
                header: 'digital_poster'.tr,
                about: "grow_presence".tr,
                tittle: 'instant_design'.tr,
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

  Widget _uniqTools2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: freeToolsCard(
              header: 'human_resources'.tr,
              about: "connect_job_seekers".tr,
              tittle: 'instant_apply'.tr,
              imageUrl: 'assets/lottie/HRMS.json',
              gradientColors: gradientColors[0],
              width: 70,
              onTap: () {
                if (UserRepository.getSUID() == null) {
                  Get.toNamed(Routes.login);
                  return;
                }
                if (context.read<UserProvider>().hasBusiness) {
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
                header: 'digital_visiting_card'.tr,
                about: "design_visiting_cards".tr,
                tittle: 'instant_use'.tr,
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

  Widget _dailyNeeds(BuildContext context) {
    final List<Category> categories =
        convertPopularItemsToCategories(popularItem);
    if (categories.isEmpty) {
      return const Center(child: CategorySkleton());
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        decoration: serviceItemDecoration,
        child: Column(
          children: [
            _sectionHeader(
              title: "${'dailyNeeds'.tr} ${categories.length}",
              onViewAll: () {
                Get.toNamed('/viewAll', arguments: {
                  'category': categories,
                  'message': 'dailyNeeds'.tr,
                });
              },
            ),
            _horizontalCategoryList(
              context: context,
              list: categories,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bannerTopShow(BuildContext context) {
    return Selector<UserProvider, List<String>>(
      selector: (_, p) => p.purchaseTopBanners,
      builder: (context, imageUrls, _) {
        if (imageUrls.isEmpty) {
          return Center(child: BannerSkleton());
        }
        return bannerTopShow(imageUrls);
      },
    );
  }

  Widget _bannerMiddleShow(BuildContext context) {
    return Selector<UserProvider, List<String>>(
      selector: (_, p) => p.purchaseMiddleBanners,
      builder: (context, imageUrls, _) {
        if (imageUrls.isEmpty) {
          return Center(child: BannerSkleton());
        }
        return bannerMiddleShow(imageUrls);
      },
    );
  }

  Widget _bannerBottomShow(BuildContext context) {
    return Selector<UserProvider, List<String>>(
      selector: (_, p) => p.purchaseBottomBanners,
      builder: (context, imageUrls, _) {
        if (imageUrls.isEmpty) {
          return Center(child: BannerSkleton());
        }
        return bannerBottomShow(imageUrls);
      },
    );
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
                TxtName: "${'popularBrands'.tr} ",
                textStyle: AppFonts.raleway(size: 18, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 140,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            itemExtent: 176.0,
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
        'category'.tr: list,
        'data': category,
      });
    } else {
      Get.toNamed(Routes.servicesPage, arguments: {
        'category'.tr: category,
      });
    }
  }

  Widget _recomended(BuildContext context) {
    final recomended =
        Provider.of<RecomendedServices>(context).recomendedServices;
    if (recomended.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        decoration: serviceItemDecoration,
        child: Column(
          children: [
            _sectionHeader(
              title: 'recent_visit'.tr,
              onViewAll: () {
                Get.toNamed(
                  Routes.viewAll,
                  arguments: {
                    'category'.tr: recomended,
                    'message'.tr: 'recent_visit'.tr,
                  },
                );
              },
            ),
            _horizontalCategoryList(
              context: context,
              list: recomended,
            ),
          ],
        ),
      ),
    );
  }

  Widget _referContainer(BuildContext context) {
    return Selector<UserProvider, String?>(
      selector: (_, p) => p.user?.referCode,
      builder: (context, referCode, _) {
        if (referCode == null) return const SizedBox.shrink();
        final upperReferCode = referCode.toUpperCase();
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
                      RepaintBoundary(
                        child: SizedBox(
                            height: 200,
                            child: Lottie.asset(
                                'assets/lottie/Animation - 1748340266077.json')),
                      ),
                      goToSite(context),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "refer_earn".tr,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Text(
                          "refer_earn_msg".tr,
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Row(
                          children: [
                            SranKText(TxtName: upperReferCode),
                            SrankIcon(
                              icon: Icons.share,
                            ).onTap(() {
                              ReferHelper.shareRefer(
                                  context, "share".tr, upperReferCode);
                            })
                          ],
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Wrap(
                          spacing: 8,
                          children: _buildSocialIcons(upperReferCode),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 40,
              )
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSocialIcons(String referCode) {
    final List<Widget> icons = [];
    icons.add(
        _socialIcon(FontAwesomeIcons.facebookF.data, 'facebook'.tr, referCode));
    icons.add(_socialIcon(FontAwesomeIcons.message.data, 'sms'.tr, referCode));
    icons.add(
        _socialIcon(FontAwesomeIcons.whatsapp.data, 'whatsapp'.tr, referCode));
    return icons;
  }

  Widget _socialIcon(IconData icon, String platform, String referCode) {
    return GestureDetector(
      onTap: () => ReferHelper.shareRefer(context, platform, referCode),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: const BoxDecoration(),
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
        return const Color(0xFF3b5998);
      case 'message':
        return const Color(0xFF7A6B74);
      case 'whatsapp':
        return const Color(0xFF25D366);
      default:
        return Colors.black;
    }
  }
}
