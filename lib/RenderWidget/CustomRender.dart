import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:srankbazaar/Constant/AppFonts.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../CustomFunction.dart';
import '../Model/Dynamic/Category.dart';


Widget homeShowContainer(Category category) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 38,
            width: 38,
            child: checkUrlFormat(category.categoryImage)
                ? CachedImage(
              imageUrl: category.categoryImage,
            )
                : Image.asset(
              category.categoryImage,
              fit: BoxFit.cover,
            ),
          ),
        ),

        const SizedBox(height: 6),

        Flexible(
          child: Text(
            capitalizeFirstLetter(
              str: category.categoryName.tr,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.poppins(
              size: 11,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget profileItem({
  required int index,
  required String imageUrl,
  required String name,
  required String description,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 10),
      child: Container(
        decoration: BoxDecoration(
          color: CustomColor.backgroundBar,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              // Image with white background
              SizedBox(
                width: 60,
                height: 60,
                child: ClipRRect(
                  child: CachedImage(
                    imageUrl: imageUrl,
                    width: 60,
                    height: 60,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Name & Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(capitalizeFirstLetter(str: name),
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.black87)),
                  ],
                ),
              ),

              // Button
              IconButton(
                onPressed: onTap,
                icon:
                    Icon(Icons.arrow_forward_ios, size: 18, color: Colors.blue),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget buildCard(
  BuildContext context, {
  required String imageUrl,
  required Color buttonColor,
  required String buttonText,
  required IconData buttonIcon,
  required String description,
  required VoidCallback onPressed,
}) {
  return Container(
    width: 180,
    height: 180,
    margin: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          child: imageUrl.startsWith('http')
              ? CachedImage(
                  imageUrl: imageUrl,
                  height: 70,
                  width: double.infinity,
                )
              : SizedBox(height: 70, width: 70, child: Image.asset(imageUrl)),
        ),
        const SizedBox(height: 6),
        ElevatedButton.icon(
          onPressed: onPressed,
          icon: FaIcon(buttonIcon, size: 12),
          label: Text(
            buttonText,
            style: const TextStyle(fontSize: 11),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 3,
            minimumSize: const Size(140, 32),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            description,
            style: const TextStyle(fontSize: 9.5, color: Colors.black87),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

void showCustomSnackBar(String title, String message, {Color? color}) {
  Get.snackbar(
    title,
    message,
    backgroundColor: color ?? Colors.green.shade700,
    colorText: Colors.white,
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    borderRadius: 12,
    duration: const Duration(seconds: 1),
    isDismissible: true,
    forwardAnimationCurve: Curves.easeOutBack,
    animationDuration: const Duration(milliseconds: 400),
    mainButton: TextButton(
      onPressed: () {
        Get.closeCurrentSnackbar();
      },
      child: const Text(
        'OK',
        style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

void showTopSnackBar(BuildContext context, String message, {String? imageUrl}) {
  final overlay = Overlay.of(context);
  final animationController = AnimationController(
    vsync: Navigator.of(context),
    duration: const Duration(milliseconds: 400),
  );

  final fadeAnimation = CurvedAnimation(
    parent: animationController,
    curve: Curves.easeInOut,
  );

  final slideAnimation = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: animationController,
    curve: Curves.easeOutCubic,
  ));

  late OverlayEntry overlayEntry;
  overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 16,
      right: 16,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: SlideTransition(
          position: slideAnimation,
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade800,
                    Colors.green.shade600,
                    Colors.green.shade400,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      height: double.infinity,
                      child: Lottie.asset(
                          'assets/lottie/Animation - 1747211256790.json'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 12),
                        child: Text(
                          message,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);
  animationController.forward();

  Future.delayed(const Duration(seconds: 3), () async {
    await animationController.reverse();
    overlayEntry.remove();
    animationController.dispose();
  });
}
