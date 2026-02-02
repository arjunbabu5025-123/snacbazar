import 'package:palette_generator/palette_generator.dart';
import 'package:screenshot/screenshot.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'package:srankbazaar/HRMS/Layout/CustomLayout.dart';
import '../../CustomWidget/Modern.dart';
import '../../Model/Dynamic/BusinessModel.dart';
import '../../Model/Dynamic/PostershowDigital.dart';
import '../../Model/Dynamic/User.dart';
import '../ReferCoin/BackEnd/ReferHelper.dart';

class ColorProvider with ChangeNotifier {
  int selectedIndex = 0;

  void selectColor(int index) {
    if (index < 0) return;
    selectedIndex = index;
    notifyListeners();
  }

  // ✅ Safe getter
  Color getSelectedColor(List<Color> colors) {
    if (colors.isEmpty) return Colors.grey; // fallback
    if (selectedIndex >= colors.length) {
      return colors.first; // fallback
    }
    return colors[selectedIndex];
  }
}

class DigitalPosterPreview extends StatefulWidget {
  const DigitalPosterPreview({super.key});

  @override
  State<DigitalPosterPreview> createState() => _DigitalPosterPreviewState();
}

class _DigitalPosterPreviewState extends State<DigitalPosterPreview> {
  late Poster postersbusiness;
  User? user;
  late Future<List<Color>> colorFuture;
  BusinessModel? busssinessData;

  final ScreenshotController screenshotController = ScreenshotController();
  final Map<String, List<Color>> _posterColorsCache = {};

  Future<List<Color>> extractTopColors(String imageUrl) async {
    if (_posterColorsCache.containsKey(imageUrl)) {
      return _posterColorsCache[imageUrl]!;
    }

    try {
      final imageProvider = NetworkImage(imageUrl);
      final PaletteGenerator paletteGenerator =
          await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 5,
      );

      List<Color> dominantColors = paletteGenerator.colors.take(5).toList();

      if (dominantColors.isEmpty) {
        dominantColors = [Colors.grey, Colors.blueGrey];
      }

      _posterColorsCache[imageUrl] = dominantColors;
      return dominantColors;
    } catch (e) {
      debugPrint("Color extract error: $e");
      return [Colors.grey, Colors.blueGrey];
    }
  }

  @override
  void initState() {
    super.initState();

    final arguments = Get.arguments as Map<String, dynamic>?;

    if (arguments != null) {
      postersbusiness = arguments['/digitalPosterPreview'] as Poster;
      user = arguments['/UserData'] as User?;
      colorFuture = extractTopColors(postersbusiness.image);
      busssinessData = arguments['/businessnsDetails'];
    } else {
      throw Exception("❌ Required arguments not found");
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorProvider = Provider.of<ColorProvider>(context);

    return FutureBuilder<List<Color>>(
      future: colorFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: CustomColor.topBars,
              title: Text(postersbusiness.name),
            ),
            body: Center(child: PlatformProgress()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: CustomColor.topBars,
              title: Text(postersbusiness.name),
            ),
            body: Center(
              child: Text("❌ Failed to load colors: ${snapshot.error}"),
            ),
          );
        }

        final colorSData = snapshot.data ?? [Colors.black, Colors.grey];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: CustomColor.topBars,
            title: Text(postersbusiness.name),
          ),
          body: Screenshot(
            controller: screenshotController,
            child: busssinessData == null
                ? postersbusiness.categoryId == '4'
                    ? SocialPoster(colorProvider.getSelectedColor(colorSData))
                    : PosterUser(colorProvider.getSelectedColor(colorSData))
                : BusinessPoster(colorProvider.getSelectedColor(colorSData)),
          ),
          bottomNavigationBar: colorSData.isEmpty
              ? null // ✅ If no colors, hide bar
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        buildActionButton(
                          icon: Icons.download,
                          label: "download".tr,
                          onTap: () =>
                              downloadImage(context, 0, screenshotController),
                        ),
                        const SizedBox(width: 20),
                        buildActionButton(
                          icon: Icons.share,
                          label: "share".tr,
                          onTap: () => ReferHelper.sharePoster(
                              postersbusiness.name,
                              context,
                              screenshotController),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        "tapColorToChangeBackground".tr,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    BottomNavigationBar(
                      type: BottomNavigationBarType.fixed,
                      currentIndex: colorProvider.selectedIndex
                          .clamp(0, colorSData.length - 1), // ✅ clamp fix
                      onTap: (index) => colorProvider.selectColor(index),
                      items: colorSData
                          .map(
                            (color) => BottomNavigationBarItem(
                              icon: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black26),
                                ),
                              ),
                              label: getColorName(color),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
        );
      },
    );
  }

  // -------------------------
  // Business Poster Widget
  // -------------------------
  Widget BusinessPoster(Color color) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedImage(imageUrl: postersbusiness.image),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(height: 85, color: color),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: ClipOval(
                child: CachedImage(
                  imageUrl: busssinessData!.businessImage ?? "",
                  width: 50,
                  height: 50,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 6,
            left: 20,
            right: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ModerContainer(
                      child: SranKText(
                          TxtName: busssinessData!.businessName!, Txtsize: 15),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
                Row(
                  children: [
                    SranKText(
                      TxtName: capitalizeFirstLetter(
                          str: busssinessData!.businessSubCategoryName!),
                      Txtfontweight: FontWeight.w500,
                      Txtsize: 15,
                      textlength: 100,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.phone_android,
                              size: 16, color: Colors.black),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              busssinessData?.mobileNumber ?? "noMobile".tr,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 14,
                      width: 1,
                      color: Colors.grey,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.email,
                              size: 16, color: Colors.black),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              busssinessData?.email ?? "noEmail".tr,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.grey, thickness: 1, height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on,
                          size: 14, color: Colors.black),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          busssinessData!.fullAddress ?? "noAddress".tr,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------
  // User Poster Widget
  // -------------------------
  Widget PosterUser(Color color) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          final profileSize = width * 0.18;
          final gradientHeight = height * 0.19;
          final spacing = width * 0.03;

          return Stack(
            fit: StackFit.expand,
            children: [
              CachedImage(imageUrl: postersbusiness.image),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(height: gradientHeight, color: color),
              ),
              Positioned(
                bottom: gradientHeight - profileSize * 0.6,
                left: spacing,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: ClipOval(
                    child: CachedImage(
                      imageUrl: user?.profilePicture ?? "",
                      width: profileSize,
                      height: profileSize,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: spacing * 0.1,
                left: spacing,
                right: spacing,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: profileSize + spacing),
                      child: Row(
                        children: [
                          SranKText(
                            TxtName: user?.name ?? "noName".tr,
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                          SizedBox(width: spacing * 0.5),
                          SizedBox(
                            height: width * 0.035,
                            child:
                                const VerticalDivider(color: Colors.pinkAccent),
                          ),
                          SizedBox(width: spacing * 0.5),
                          Expanded(
                            child: SranKText(
                              TxtName: user?.occupation ?? "noOccupation".tr,
                              Txtsize: 11,
                              Txtfontweight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: spacing * 0.2),
                    Padding(
                      padding: EdgeInsets.only(left: profileSize + spacing),
                      child: Row(
                        children: [
                          const Icon(Icons.contact_mail,
                              size: 14, color: Colors.black),
                          SizedBox(width: spacing * 0.5),
                          Text(
                            user?.mobile ?? "noMobile".tr,
                            style: const TextStyle(
                                fontSize: 10, fontWeight: FontWeight.w500),
                          ),
                          SizedBox(
                            height: width * 0.035,
                            child:
                                const VerticalDivider(color: Colors.pinkAccent),
                          ),
                          Expanded(
                            child: Text(
                              user?.email ?? "noEmail".tr,
                              style: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Colors.greenAccent,
                      thickness: 0.7,
                      height: spacing,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment
                          .center, // Row ko center align karega
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.black),
                        SizedBox(width: spacing * 0.2),
                        Flexible(
                          child: Text(
                            user?.address ?? "noAddress".tr,
                            style: const TextStyle(fontSize: 11),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign:
                                TextAlign.center, // Text ko center align karega
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget SocialPoster(Color color) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          final profileSize = width * 0.25;
          final gradientHeight = height * 0.32;
          final spacing = width * 0.03;

          // ✅ Dynamic font sizes
          final double nameSize = width * 0.05; // ~16 on 320px
          final double occupationSize = width * 0.035; // ~11 on 320px
          final double contactSize = width * 0.032; // ~10 on 320px

          return Stack(
            fit: StackFit.expand,
            children: [
              CachedImage(imageUrl: postersbusiness.image),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(height: gradientHeight, color: color),
              ),
              Positioned(
                bottom: gradientHeight - profileSize * 0.6,
                left: spacing,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: ClipOval(
                    child: CachedImage(
                      imageUrl: user?.profilePicture ?? "",
                      width: profileSize,
                      height: profileSize,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: spacing * 0.1,
                left: spacing,
                right: spacing,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: profileSize + spacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SranKText(
                            TxtName: user?.name ?? "noName".tr,
                            Txtsize: nameSize,
                            Txtfontweight: FontWeight.w600,
                          ),
                          SranKText(
                            TxtName: user?.occupation ?? "noOccupation".tr,
                            Txtsize: occupationSize,
                            Txtfontweight: FontWeight.w500,
                          ),
                          SizedBox(height: spacing * 0.2),
                          Row(
                            children: [
                              const Icon(Icons.contact_mail,
                                  size: 14, color: Colors.black),
                              SizedBox(width: spacing * 0.5),
                              Text(
                                user?.mobile ?? "noMobile".tr,
                                style: TextStyle(
                                  fontSize: contactSize,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            user?.email ?? "noEmail".tr,
                            style: TextStyle(
                              fontSize: contactSize,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Colors.greenAccent,
                      thickness: 0.7,
                      height: spacing,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment
                          .center, // Row ko center align karega
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.black),
                        SizedBox(width: spacing * 0.2),
                        Flexible(
                          child: Text(
                            user?.address ?? "noAddress".tr,
                            style: const TextStyle(fontSize: 11),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign:
                                TextAlign.center, // Text ko center align karega
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String getColorName(Color color) {
    int r = color.red;
    int g = color.green;
    int b = color.blue;

    // Approximate color detection
    if (r < 60 && g < 60 && b < 60) return "Black";
    if (r > 200 && g > 200 && b > 200) return "White";
    if (r > 200 && g < 80 && b < 80) return "Red";
    if (r < 80 && g > 200 && b < 80) return "Green";
    if (r < 80 && g < 80 && b > 200) return "Blue";
    if (r > 150 && g > 150 && b < 80) return "Yellow";
    if (r > 200 && g > 100 && b < 50) return "Orange";
    if (r > 150 && g < 100 && b > 150) return "Purple";
    if (r > 100 && g > 100 && b > 100 && r < 200) return "Grey";

    // Custom matches (your provided examples)
    if (r == 52 && g == 25 && b == 20) return "Dark Maroon";
    if (r == 34 && g == 113 && b == 142) return "Teal Blue";
    if (r == 240 && g == 226 && b == 194) return "Beige";

    // Fallback: generate closest approx name
    return _approximateColor(r, g, b);
  }

  String _approximateColor(int r, int g, int b) {
    if (r > g && r > b) {
      if (g > b) return "Reddish Brown";
      return "Reddish";
    }
    if (g > r && g > b) {
      return "Greenish";
    }
    if (b > r && b > g) {
      return "Bluish";
    }
    return "Unknown";
  }
}
