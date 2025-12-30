import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';
import 'package:srankbazaar/SrankBazaar.dart';

import '../Constant/ConstantColor.dart';
import '../CustomWidget/BottomSheets.dart';
import '../CustomWidget/SrankIconsButton.dart';
import '../CustomWidget/TextFieldaddBusiness.dart';
import '../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../StateManagement/CustomScrollProvider.dart';

class RatingController extends GetxController {
  var rating = 3.0.obs;
  var isSheetOpen = false.obs;

  void updateRating(double value) {
    rating.value = value;
  }
}

class RatingWidgetBar extends StatelessWidget {
  final String businessId; // <- FIXED: now required in constructor
  final RatingController controller = Get.put(RatingController());

  RatingWidgetBar({super.key, required this.businessId});

  Widget _ratingBar(BuildContext context) {
    return RatingBar.builder(
      initialRating: controller.rating.value,
      minRating: 1,
      direction: Axis.horizontal,
      allowHalfRating: false,
      itemCount: 5,
      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
      itemBuilder: (context, _) => const Icon(
        Icons.star,
        color: Colors.amber,
      ),
      onRatingUpdate: (rating) {
        controller.updateRating(rating);
        if (!controller.isSheetOpen.value) {
          controller.isSheetOpen.value = true; // lock it
          onSheetShowContents(
            context,
            _ratingField(context, rating.toString()),
          );
        }
      },
    );
  }

  Widget _ratingField(BuildContext context, String rating) {
    final TextEditingController dscCont = TextEditingController();
    final user = Provider.of<UserProvider>(context, listen: false).user;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: (user!.profilePicture).isNotEmpty
                      ? NetworkImage(user.profilePicture)
                      : null,
                  child: (user.profilePicture).isEmpty
                      ? const Icon(Icons.person, size: 30, color: Colors.grey)
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SranKText(
                      TxtName: user.name,
                      Txtsize: 16,
                      Txtfontweight: FontWeight.bold,
                      TxtColor: Colors.black87,
                    ),
                    const SizedBox(height: 4),
                    SranKText(
                      TxtName: "Share your experience",
                      Txtsize: 14,
                      Txtfontweight: FontWeight.w400,
                      TxtColor: Colors.grey[700],
                    ),
                  ],
                ),
              ],
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child:
                  SrankIcon(icon: Icons.clear, color: CustomColor.primaryColor),
            ),
          ],
        ),

        const SizedBox(height: 24),

        /// --- Rating Info ---
        SranKText(
          TxtName: "yourRating".tr,
          Txtsize: 16,
          Txtfontweight: FontWeight.w600,
          TxtColor: Colors.black87,
        ),
        const SizedBox(height: 8),
        _ratingBar(context), // <- this will avoid recursion loop
        const SizedBox(height: 24),

        SranKText(
          textlength: 100,
          TxtName: "describeyourexperience".tr,
          Txtsize: 14,
          Txtfontweight: FontWeight.w500,
          TxtColor: Colors.grey[800],
        ),
        const SizedBox(height: 8),
        FromTextField(
          autofocus: true,
          maxLines: 2,
          controller: dscCont,
          hintText: 'writeSomething'.tr,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: () async {
              await SrankBazaar.sendFeedback(
                businessId: businessId,
                desc: dscCont.text,
                rating: rating,
                context: context,
                user: user,
              );
              final provider =
                  Provider.of<ScrollStateProvider>(context, listen: false);
              await provider.reviewModelMessFun(businessId);
              await provider.reviewCountFun(businessId);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("thankForGiveRate".tr)),
                );
              }
            },
            icon: const Icon(Icons.send),
            label: Text("post".tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(child: _ratingBar(context));
  }
}
