import 'package:srankbazaar/Comptech.dart';
import 'package:youtube_details/src/Model/channel_details_model.dart';

import 'YouTubePosts.dart';
import 'YouTubeShort.dart';
import 'YouTubeVideos.dart';

class Youtubehome extends StatefulWidget {
  const Youtubehome({super.key});

  @override
  State<Youtubehome> createState() => _YoutubehomeState();
}

class _YoutubehomeState extends State<Youtubehome>
    with SingleTickerProviderStateMixin {
  late ChannelDetailsModel detail;
  late TabController _tab;

  @override
  void initState() {
    super.initState();

    /// Correct argument key
    detail = Get.arguments['detail']; // 🔥 no future, direct data
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      /// TOP BAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black),

        title: Row(
          children: [
            /// Channel Image
            CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(detail.profileImage ?? ""),
            ),
            const SizedBox(width: 10),

            /// Channel Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.title ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black),
                  ),
                  SranKText(
                    TxtName: detail.meta ?? "",
                    Txtsize: 11,
                    Txtfontweight: FontWeight.w500,
                  )
                ],
              ),
            ),
          ],
        ),

        /// Tab Bar
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(45),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tab,
              indicatorColor: Colors.red,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              tabs: const [
                Tab(text: "Videos"),
                Tab(text: "Shorts"),
                Tab(text: "Posts"),
              ],
            ),
          ),
        ),
      ),

      /// BODY
      body: TabBarView(
        controller: _tab,
        children: [
          const Youtubevideos(),
          const Youtubeshort(),
          const YoutubePosts()
        ],
      ),
    );
  }
}
