import 'package:flutter/material.dart';
import 'package:srankbazaar/HRMS/Layout/CustomLayout.dart';
import 'package:srankbazaar/bittudev.dart';
import 'package:youtube_details/src/Model/channel_details_model.dart';
import 'package:youtube_details/youtube_details.dart';
import '../../CustomHelperClass/CustomWidget.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../../CustomWidget/SrankButton.dart';
import '../../CustomWidget/SrankIconsButton.dart';
import '../../CustomWidget/SrankText.dart';
import '../../CustomWidget/TextFieldaddBusiness.dart';

class ConnectYoutubeSheet extends StatefulWidget {
  final Function(String channelId, ChannelDetailsModel model)?
      onTap; // 👈 Added callback

  const ConnectYoutubeSheet({super.key, this.onTap});

  @override
  State<ConnectYoutubeSheet> createState() => _ConnectYoutubeSheetState();
}

class _ConnectYoutubeSheetState extends State<ConnectYoutubeSheet> {
  final TextEditingController channelId =
      TextEditingController(text: 'srankbazaar1');
  ChannelDetailsModel? channelDetail;
  bool isLoading = false;

  @override
  void dispose() {
    channelId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        SranKText(TxtName: 'Connect Your YouTube Channel', Txtsize: 16),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FromTextField(
                controller: channelId,
                hintText: "YouTube Channel ID",
                prefixText: "@",
              ),
            ),
            !isLoading
                ? SrankIcon(
                    iconSize: 40,
                    icon: Icons.double_arrow,
                    onPressed: () async {
                      setState(() => isLoading = true);

                      final yt = YouTubeDetails.getInstance;
                      final result = await yt.fetchChannelDetails(
                          channelId: channelId.text);

                      setState(() {
                        channelDetail = result;
                        isLoading = false;
                      });
                    },
                  )
                : PlatformProgress(size: 2, height: 40, width: 60),
          ],
        ),
        if (channelDetail != null) ...[
          const SizedBox(height: 8),
          channelDetailsCard(
            channelDetail!,
           'Save Now',
            channelId.text,
            (id, detail) {
              if (widget.onTap != null) {
                widget.onTap!(id, detail); // 👈 call callback with channelId + model
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
