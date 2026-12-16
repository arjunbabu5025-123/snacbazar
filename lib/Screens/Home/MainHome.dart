import 'package:srankbazaar/bittudev.dart';
import '../../Chat/ChatListPage.dart';
import '../../Comptech.dart';
import 'package:iconsax/iconsax.dart';
import '../../service/media_recovery_service.dart';
import '../../service/payment_recovery_service.dart';
import 'Home.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with WidgetsBindingObserver {
  final Set<int> _activatedTabs = <int>{0};
  bool _isAppResumed = true;
  bool _initialReconciled = false;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _isAppResumed = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await MediaRecoveryService.instance.recoverAndNavigateFromMain(context);
      if (!mounted) return;
      final currentLifecycle = WidgetsBinding.instance.lifecycleState;
      // If Android recreated CheckoutActivity on top of MainActivity, wait for
      // AppLifecycleState.resumed when CheckoutActivity finishes before reconciling.
      if (currentLifecycle == null ||
          currentLifecycle == AppLifecycleState.resumed) {
        _initialReconciled = true;
        await PaymentRecoveryService.instance
            .reconcilePendingPayments(context, isColdStart: true);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final nextResumed = state == AppLifecycleState.resumed;
    if (_isAppResumed != nextResumed && mounted) {
      setState(() {
        _isAppResumed = nextResumed;
      });
    }
    if (nextResumed && mounted) {
      final isCold = !_initialReconciled;
      _initialReconciled = true;
      PaymentRecoveryService.instance
          .reconcilePendingPayments(context, isColdStart: isCold);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<BottomNavBarProvider>(context);
    final selectedIndex = navProvider.selectedIndex;
    if (selectedIndex != 2) {
      _activatedTabs.add(selectedIndex);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        extendBody: true,
        body: WillPopScope(
          onWillPop: () async {
            bool exit = await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('exit_app'.tr),
                content: Text('are_you_sure_exit'.tr),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      child:
                          Text('no'.tr, style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      child:
                          Text('yes'.tr, style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
            return exit;
          },
          child: SafeArea(
            top: false,
            bottom: false,
            child: Scaffold(
              body: IndexedStack(
                index: selectedIndex,
                children: <Widget>[
                  TickerMode(
                    enabled: selectedIndex == 0 && _isAppResumed,
                    child: const Home(),
                  ),
                  _activatedTabs.contains(1)
                      ? const Chatlistpage()
                      : const SizedBox.shrink(),
                  const SizedBox.shrink(),
                  _activatedTabs.contains(3)
                      ? const UserOffer()
                      : const SizedBox.shrink(),
                  _activatedTabs.contains(4)
                      ? const Account()
                      : const SizedBox.shrink(),
                ],
              ),
              bottomNavigationBar:
                  _buildBottomNavBar(context, navProvider),
              floatingActionButton: Selector<UserProvider, bool>(
                selector: (_, provider) => provider.hasBusiness,
                builder: (context, hasBusiness, _) =>
                    _buildFAB(context, hasBusiness),
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerDocked,
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Bottom Navigation Bar
  Widget _buildBottomNavBar(
      BuildContext context, BottomNavBarProvider navProvider) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18), topRight: Radius.circular(18)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green.shade600,
              CustomColor.hometopBars,
              CustomColor.hometopBars,
              CustomColor.hometopBars,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: BottomNavigationBar(
          iconSize: 22,
          type: BottomNavigationBarType.fixed,
          currentIndex: navProvider.selectedIndex,
          onTap: (index) => navProvider.setIndex(index),
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white70,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Icon(navProvider.selectedIndex == 0
                  ? Iconsax.home5
                  : Iconsax.home_1),
              label: 'home'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(navProvider.selectedIndex == 1
                  ? Iconsax.message5
                  : Iconsax.message),
              label: 'chats'.tr,
            ),
            BottomNavigationBarItem(
              icon: SizedBox(height: 24, width: 24),
              label: 'add'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(navProvider.selectedIndex == 3
                  ? Iconsax.discount_shape5
                  : Iconsax.discount_shape),
              label: 'offers'.tr,
            ),
            BottomNavigationBarItem(
              icon: UserRepository.getSUID() != null
                  ? SizedBox(
                      width: 25,
                      height: 25,
                      child: Selector<UserProvider, String>(
                        selector: (_, provider) =>
                            provider.user?.profilePicture ?? '',
                        builder: (context, pictureUrl, _) =>
                            profileIcon(pictureUrl, true),
                      ),
                    )
                  : const Icon(Icons.person_outline, size: 22),
              activeIcon: UserRepository.getSUID() != null
                  ? SizedBox(
                      width: 25,
                      height: 25,
                      child: Selector<UserProvider, String>(
                        selector: (_, provider) =>
                            provider.user?.profilePicture ?? '',
                        builder: (context, pictureUrl, _) =>
                            profileIcon(pictureUrl, false),
                      ),
                    )
                  : const Icon(Icons.person, size: 22),
              label:
                  UserRepository.getSUID() == null ? "login".tr : 'account'.tr,
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Center Floating Add Button
  Widget _buildFAB(BuildContext context, bool hasBusiness) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black45,
      child: GestureDetector(
        onTap: () => showIosStyleSheet(context, hasBusiness),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  startAngle: 0,
                  endAngle: 3.14 * 2,
                  colors: [
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.9),
                    Colors.transparent,
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 0.5, 1.0],
                ),
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: CustomColor.jobtopBars,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                color: Colors.white,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget profileIcon(String pictureUrl, bool active) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 36,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Profile Image with Black Border
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? Colors.black : Colors.white,
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: pictureUrl.isNotEmpty
                    ? ResizeImage(
                        NetworkImage(pictureUrl),
                        width: 100,
                      )
                    : null,
                child: pictureUrl.isEmpty
                    ? const Icon(Icons.person, color: Colors.grey)
                    : null,
              ),
            ),

            // Active icon overlay
            if (active == true)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade700,
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(3),
                  child: const Icon(
                    Icons.menu_sharp,
                    size: 6,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void showIosStyleSheet(BuildContext context, bool hasApproved) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.2),
      builder: (_) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: Colors.white.withOpacity(0.85),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildMenuItem(
                  const FaIcon(FontAwesomeIcons.briefcase,
                      color: Colors.deepPurple),
                  "business".tr,
                  "for_business_listing".tr,
                ).onTap(() {
                  Navigator.of(context).pop();
                  if (UserRepository.getSUID() == null) {
                    Get.toNamed(Routes.login);
                  } else {
                    Get.toNamed(Routes.addBusinessDetails);
                  }
                }),
                buildMenuItem(
                  const FaIcon(FontAwesomeIcons.users,
                      color: Colors.deepPurple),
                  hasApproved ? "post_job".tr : 'search_job'.tr,
                  "looking_to_hire".tr,
                ).onTap(() {
                  Navigator.of(context).pop();
                  if (UserRepository.getSUID() == null) {
                    Get.toNamed(Routes.login);
                  } else {
                    Get.toNamed(
                        hasApproved ? Routes.jobHiring : Routes.humanResource);
                  }
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildMenuItem(Widget icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 22,
            child: icon,
          ),
          const SizedBox(width: 10),
          Expanded(
            // Prevent overflow
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withOpacity(0.6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis, // Cleanly trim overflow
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
