import 'package:flutter/material.dart';
import 'package:youtube_details/youtube_details.dart';
import '../../UserRepository.dart';

class Youtubeshort extends StatefulWidget {
  const Youtubeshort({super.key});

  @override
  State<Youtubeshort> createState() => _YoutubeshortsState();
}

class _YoutubeshortsState extends State<Youtubeshort> {
  Future<List<ShortModel>>? _channelFuture;

  @override
  void initState() {
    super.initState();
    _channelFuture = YouTubeDetails.getInstance
        .fetchShorts(channelId: UserRepository.getYouTubeID()!);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ShortModel>>(
      future: _channelFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.red),
          );
        }

        final shorts = snapshot.data!;
        if (shorts.isEmpty) {
          return const Center(child: Text("No shorts found"));
        }
        return Column(
          children: [
            // (Any widget like Text / Buttons / Tabs)

            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: shorts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final short = shorts[index];

                  return GestureDetector(
                    onTap: () {},
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              short.thumbnail ?? "",
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.8),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  short.title ?? "",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  short.views ?? "",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
