import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../CustomHelperClass/UrlHelper.dart';
import '../CustomWidget/BottomSheets.dart';
import '../Model/Dynamic/BusinessProfile.dart';
import '../Screens/Services/ServicesProvider/LikeProvider.dart';
import '../Screens/Services/ServicesProvider/SaveProvider.dart';
import '../UserRepository.dart';

class BusinessCardWidget extends StatelessWidget {
  final BusinessProfile list;

  const BusinessCardWidget({super.key, required this.list});

  @override
  Widget build(BuildContext context) {
    final likeProvider = Provider.of<LikeProvider>(context, listen: false);
    final saveProvider = Provider.of<SaveProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      saveProvider.fetchSave(list.businessId!);
      if (!likeProvider.likes.containsKey(list.businessId)) {
        likeProvider.fetchLike(list.businessId!);
      }
    });

    return Stack(
      children: [
        Card(
          color: Colors.white,
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ----- Business Row -----
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedImage(
                        imageUrl: list.businessImage ?? "",
                        width: 80,
                        height: 80,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Business Name
                          Padding(
                            padding: const EdgeInsets.only(right: 50),
                            child: SranKText(
                              maxLines:1,
                              TxtName: capitalizeFirstLetter(str: "${list.businessName}"),
                              textlength: 20,
                              Txtsize: 14,
                              textAlign: TextAlign.start,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'We are ${list.businessType} | Since ${list.yearOfEstablished ?? "N/A"}',
                            style: const TextStyle(fontSize: 10),
                          ),
                          Text(
                            '${list.totalUserRating ?? 0} Reviews',
                            style: const TextStyle(fontSize: 10),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${businessListOpenClose(list, context) == "Open" ? "🟢 Open" : "🔴 Close"}  |  ${double.tryParse(list.distance ?? "0")?.toStringAsFixed(2)} KM',
                            style: const TextStyle(fontSize: 10),
                          ),
                          const SizedBox(height: 4),
                          // Location row
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.green, size: 16),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${list.area ?? ''}, ${list.district ?? ''}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Delivery row
                          Row(
                            children: [
                              const Icon(Icons.delivery_dining, color: Colors.green, size: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  color: Colors.yellow[700],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('FREE', style: TextStyle(fontSize: 6, color: Colors.white)),
                              ),
                              Expanded(
                                child: Text(
                                  '${list.logistryRange ?? "0"} Km Delivery',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ],
                ),

                // ----- Buttons Row -----
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _button('Call Now', Colors.blue, Colors.white, onTap: () {
                      if (UserRepository.getSUID() == null) {
                        Get.toNamed('/login');
                        return;
                      }
                      SrankBazaar.championUpdate(
                          businessId: list.businessId!,
                          clickedSrankId: UserRepository.getSUID());
                      UrlHelper.call(context, list.mobileNumber!);
                    }),
                    _button('Enquiry', Colors.white, Colors.green, border: true, onTap: () {
                      if (UserRepository.getSUID() == null) {
                        Get.toNamed('/login');
                        return;
                      }
                      onSheetShowContents(
                        context,
                        enquiryBusiness(context, list),
                      );
                    }),
                    _button('Website', Colors.white, Colors.black, border: true,
                        onTap: () => UrlHelper.openUrl(context, list.website.toString())),
                    _button('WhatsApp', Colors.white, Colors.green, border: true, onTap: () {
                      if (UserRepository.getSUID() == null) {
                        Get.toNamed('/login');
                        return;
                      }
                      UrlHelper.whatsapp(context, list.whatsappNumber!);
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),

        // ----- Verified Badge -----
        Positioned(
          top: 10,
          left: -65,
          child: list.status != 'pending'
              ? RepaintBoundary(
                  child: SizedBox(
                    height: 20,
                    child: Image.asset(
                      'assets/verified_2x.gif',
                      width: 200,
                      height: 200,
                      cacheWidth: 120,
                      cacheHeight: 54,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
              : Row(
            children: [
              Icon(Icons.check_circle, size: 18, color: Colors.orange),
              SizedBox(width: 4),
              Text("pending".tr,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Positioned(
          top: 35,
          right: 0,
          child: Consumer<SaveProvider>(
            builder: (context, provider, _) {
              final saved = provider.isSaved(list.businessId!);

              return SrankIcon(
                onPressed: () {
                  if (UserRepository.getSUID() == null) {
                    Get.toNamed('/login');
                    return;
                  }
                  provider.toggleSave(list.businessId!);
                },
                icon: Icons.save,
                iconSize: 23,
                color: saved ? Colors.green.shade500 : Colors.grey,
              );
            },
          ),
        ),

        // ----- Like & Save Buttons -----
        Positioned(
          top: 0,
          right: 0,
          child: Consumer<LikeProvider>(
            builder: (context, provider, _) {
              final liked = provider.isLiked(list.businessId!);
              final count = provider.likeCount(list.businessId!);
              return Row(
                children: [
                  Text("$count"),
                  SrankIcon(
                    onPressed: () {
                      SrankBazaar.likeFetchBusiness(list.businessId!, mode: false)
                          .then((response) {
                        if (response!.statusCode == 200) {
                          provider.fetchLike(list.businessId!);
                        }
                      });
                    },
                    icon: Icons.favorite,
                    iconSize: 23,
                    color: liked ? Colors.red : Colors.grey,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _button(String text, Color bgColor, Color textColor,
      {bool border = false, VoidCallback? onTap}) {
    return SizedBox(
      height: 34,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: border ? BorderSide(color: textColor) : BorderSide.none,
          backgroundColor: bgColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: TextStyle(fontSize: 12, color: textColor),
        ),
      ),
    );
  }
}

