import 'package:youtube_details/youtube_details.dart';

import '../../../Comptech.dart';
import '../../../CustomHelperClass/CustomWidget.dart';
import '../../../CustomWidget/BottomSheets.dart';
import '../../../Model/Dynamic/BusinessModel.dart';
import '../../../UserRepository.dart';
import '../../YouTube/ConnectYoutubeSheet.dart';
import '../layout/business_list_progress.dart';

class BusinessListCard extends StatefulWidget {
  final BusinessModel business;
  final int percentage;
  const BusinessListCard({super.key, required this.business, required this.percentage});

  @override
  State<BusinessListCard> createState() => _BusinessListCardState();
}

class _BusinessListCardState extends State<BusinessListCard> {
  Future<ChannelDetailsModel?>? _channelFuture;

  @override
  void initState() {
    super.initState();

    if (UserRepository.getYouTubeID() != null) {
      _channelFuture = YouTubeDetails.getInstance
          .fetchChannelDetails(channelId: UserRepository.getYouTubeID()!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final business = widget.business;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8,
      ),
      constraints: BoxConstraints(
          minHeight:
              showYoutubeChannel(business.businessCategoryId!) ? 160 : 120),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          /// background main card
          businessMainBox(business),

          /// Status Badge
          Positioned(
            top: 4,
            left: 8,
            child: buildStatusContainer(business.status!),
          ),

          /// Edit Button
          Positioned(
            top: 4,
            right: 8,
            child: buildEditButton(),
          ),

          // Positioned(
          //   top: 105,
          //   left: 40,
          //   right: 0,
          //   child: showYoutubeChannel(business.businessCategoryId!)
          //       ? (UserRepository.getYouTubeID() == null
          //       ? buildConnectButton(context)
          //       : buildSuccessBanner())
          //       : const SizedBox(),
          // ),
          //
        ],
      ),
    );
  }

  //========================================
  // MAIN BUSINESS INFO CARD
  //========================================
  Widget businessMainBox(BusinessModel business) {
    return Stack(
      children: [
        /// Business Card
        Container(
          // space for success banner
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.withOpacity(0.28)),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            children: [
              /// Left Image
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      bottomLeft: Radius.circular(18)),
                  image: DecorationImage(
                    image: ResizeImage(
                      NetworkImage(
                        business.businessImage?.isNotEmpty == true
                            ? business.businessImage!
                            : 'https://via.placeholder.com/120',
                      ),
                      width: 330,
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              /// Right Details
              Expanded(
                child: Container(
                  color: Colors.green.shade50,
                  padding: const EdgeInsets.all(10),
                  child: Stack(
                    children: [
                      // LEFT CONTENT
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 80),
                            child: SranKText(
                              maxLines: 1,
                              TxtName: capitalizeFirstLetter(str: "${business.businessName}"),
                              textlength: 20,
                              Txtsize: 14,
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Text(
                            "business_type_label".trParams({
                              "type": business.businessType.toString(),
                            }),
                          ),

                          Text(
                            "contact_name_label".trParams({
                              "name": business.contactPersonName.toString(),
                            }),
                          ),

                          Text(
                            "phone_label".trParams({
                              "phone": business.mobileNumber.toString(),
                            }),
                          ),

                        ],
                      ),

                      // 🔥 BOTTOM RIGHT CIRCLE
                      Positioned(
                        right: -5,
                        bottom: -5,
                        child: ProfileCircleProgress(percentage: widget.percentage,
                        ),
                      ),
                    ],
                  ),
                ),
              )

            ],
          ),
        ),
      ],
    );
  }

  //========================================
  // SUCCESS BANNER — YOUTUBE LINKED UI
  //========================================
  Widget buildSuccessBanner() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: FutureBuilder(
        future: _channelFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
                child: Text("fetchingChannel".tr,
                    style: TextStyle(color: Colors.green)));
          }

          return channelDetailsCard(
            snapshot.data!,
            "view".tr,
            UserRepository.getYouTubeID()!,
            (id, detail) {
              Get.toNamed(
                Routes.youTube,
                arguments: {'detail': detail}, // yahi perfect
              );
            },
          );
        },
      ),
    );
  }

  Widget buildConnectButton(BuildContext context) {
    return InkWell(
      onTap: () {
        onSheetShowContents(
          context,
          ConnectYoutubeSheet(
            onTap: (id, detail) {
              UserRepository.setYouTubeID(id);
              setState(() {
                _channelFuture = YouTubeDetails.getInstance
                    .fetchChannelDetails(channelId: id);
              });
              Navigator.pop(context);
            },
          ),
        );
      },
      child: Container(
        height: 32,
        decoration: BoxDecoration(
          color: Colors.red.shade600,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_fill, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text("connectYouTube".tr,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }

  //========================================
  // STATUS BADGE
  //========================================
  Widget buildStatusContainer(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: status != 'pending'
            ? Colors.green.withOpacity(0.2)
            : Colors.orange.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: buildStatusBadge(status),
    );
  }


}
