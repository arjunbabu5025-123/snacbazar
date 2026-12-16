import 'package:lottie/lottie.dart';
import '../Comptech.dart';
import '../Constant/AppFonts.dart';

Widget boxCategoryContainer(
  String header,
  String about,
  String tittle,
  String imageUrl, {
  double width = 60,
  double bottomContain = 20,
  required VoidCallback onTap, // <-- callback on click
}) {
  return GestureDetector(
    onTap: onTap, // triggers when container is tapped
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        // color: Color(0xFFfafafa),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 0.8,
          color: Colors.black26,
        ),
      ),
      child: Stack(
        children: [
          // Main content
          Padding(
            padding: EdgeInsets.only(
                top: 8, left: 8, right: 8, bottom: bottomContain),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SranKText(
                  TxtName: header.tr,
                  Txtsize: 14,
                  Txtfontweight: FontWeight.w800,
                ),
                const SizedBox(height: 4),
                SranKText(
                  TxtName: about.tr,
                  textlength: 200,
                  textStyle: AppFonts.poppins(size: 9, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.shade200,
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: SranKText(
                    TxtName: tittle,
                    Txtsize: 10,
                    TxtColor: Colors.green.shade900,
                  ),
                ),
              ],
            ),
          ),

          // Bottom-right image
          Positioned(
            bottom: 0,
            right: 0,
            child: SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 1,
                child: imageUrl.endsWith('.json')
                    ? RepaintBoundary(child: Lottie.asset(imageUrl))
                    : Image.asset(
                        imageUrl,
                        fit: BoxFit.contain,
                        cacheWidth: (width * 3).round().clamp(96, 360),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget bannerTextShowOnHome({
  required BuildContext context,
  required String title,
  required String subtitle,
  required String imageUrl,
  Color? backgroundColor,
  LinearGradient? gradient,
  double? width,
  double? imageSize,
  double bottomimageSize = 10,
  double rightimageSize = 10,
}) {
  final double screenWidth = MediaQuery.of(context).size.width;
  return Container(
    width: width ?? screenWidth,
    margin: EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: backgroundColor ?? const Color(0xFF21153d),
      gradient: gradient,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        width: 0.6,
        color: Colors.black12,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.12),
          spreadRadius: 1,
          blurRadius: 8,
          offset: const Offset(2, 3),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.6),
          offset: const Offset(-2, -2),
          blurRadius: 6,
        ),
      ],
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding:
              const EdgeInsets.only(top: 8, left: 10, right: 8, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SranKText(
                TxtName: title.tr,
                textlength: 200,
                textStyle: AppFonts.openSans(
                  size: 14,
                  color: Colors.white,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              SranKText(
                TxtName: subtitle.tr,
                textlength: 200,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textStyle: AppFonts.poppins(size: 10, color: Colors.white),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -bottomimageSize,
          right: -rightimageSize,
          child: SizedBox(
            width: imageSize ?? 80,
            child: AspectRatio(
              aspectRatio: 1,
              child: imageUrl.endsWith('.json')
                  ? RepaintBoundary(child: Lottie.asset(imageUrl))
                  : Image.asset(
                      imageUrl,
                      fit: BoxFit.contain,
                      cacheWidth: ((imageSize ?? 80) * 3).round().clamp(96, 360),
                    ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget freeHalfToolsCard({
  required String header,
  required String tittle,
  required String imageUrl,
  double width = 45,
  double bottom = 0,
  double right = 0,
  required VoidCallback onTap,
  LinearGradient? gradient,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 180,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: gradient ??
            LinearGradient(
              colors: [Colors.green.shade100, Colors.green.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
        border: Border.all(
          width: 0.6,
          color: Colors.black12,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(2, 3),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.6),
            offset: const Offset(-2, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main content
          Padding(
            padding:
                const EdgeInsets.only(top: 6, left: 8, right: 8, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header (always shown)
                SranKText(
                  TxtName: header.tr,
                  textStyle: AppFonts.openSans(
                      size: 14, color: Colors.black87, weight: FontWeight.w800),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.shade200,
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: SranKText(
                    TxtName: tittle,
                    Txtsize: 11,
                    TxtColor: Colors.green.shade900,
                  ),
                ),
              ],
            ),
          ),

          // Bottom-right Lottie image bahar
          Positioned(
            bottom: -bottom,
            right: -right,
            child: SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.asset(
                  imageUrl,
                  fit: BoxFit.contain,
                  cacheWidth: (width * 3).round().clamp(96, 360),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget freeToolsCard({
  required String header,
  String? about, // optional
  required String tittle,
  required String imageUrl,
  double width = 60,
  double bottom = 8,
  double right = 8,
  double bottomContain = 20,
  required VoidCallback onTap,
  List<Color>? gradientColors,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:
              gradientColors ?? [Colors.green.shade100, Colors.green.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 0.6,
          color: Colors.black12,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(2, 3),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.6),
            offset: const Offset(-2, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main content
          Padding(
            padding: EdgeInsets.only(
                top: 8, left: 8, right: 8, bottom: bottomContain),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header (always shown)
                SranKText(
                  TxtName: header.tr,
                  textStyle: AppFonts.openSans(
                      size: 14, color: Colors.black87, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),

                // About (only show if not null or empty)
                if (about != null && about.isNotEmpty)
                  SranKText(
                    TxtName: about.tr,
                    textlength: 200,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textStyle: AppFonts.poppins(size: 9, color: Colors.black87),
                  ),
                if (about != null && about.isNotEmpty)
                  const SizedBox(height: 8),

                // Tag / title
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.shade200,
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: SranKText(
                    type: SranKTextType.heading,
                    textAlign: TextAlign.center,
                    TxtName: tittle,
                    Txtsize: 11,
                    TxtColor: Colors.green.shade900,
                  ),
                ),
              ],
            ),
          ),

          // Bottom-right Lottie image bahar
          Positioned(
            bottom: -bottom,
            right: -right,
            child: SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 1,
                child: RepaintBoundary(child: Lottie.asset(imageUrl)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
