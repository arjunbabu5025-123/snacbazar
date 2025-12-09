

import 'package:youtube_details/youtube_details.dart';

import '../../Comptech.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:youtube_details/youtube_details.dart';

import '../../UserRepository.dart';

class Youtubevideos extends StatefulWidget {
  const Youtubevideos({super.key});

  @override
  State<Youtubevideos> createState() => _YoutubevideosState();
}

class _YoutubevideosState extends State<Youtubevideos> {
  Future<List<VideosModel>>? _channelFuture;

  @override
  void initState() {
    super.initState();
    _channelFuture = YouTubeDetails.getInstance
        .fetchVideos(channelId: UserRepository.getYouTubeID()!);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<VideosModel>>(
      future: _channelFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.red),
          );
        }

        final videos = snapshot.data!;

        if (videos.isEmpty) {
          return const Center(child: Text("No videos found"));
        }

        return ListView.builder(
          itemCount: videos.length,
          padding: const EdgeInsets.only(top: 10),
          itemBuilder: (context, index) {
            final video = videos[index];

            return GestureDetector(
              onTap: () {
                // Get.toNamed(
                //   Routes.youtubePlayer,
                //   arguments: {"videoId": video.videoId},
                // );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Thumbnail + duration
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            video.thumbnail ?? "",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      /// Duration
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            video.duration ?? "",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  /// Title + views + published
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Profile icon (Optional from API)
                        CircleAvatar(
                          radius: 18,
                          backgroundImage:
                          NetworkImage(video.thumbnail ?? ""),
                        ),
                        const SizedBox(width: 10),

                        /// Text Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video.title ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${video.views} • ${video.published}",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// 3 dots menu
                        const Icon(Icons.more_vert),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
