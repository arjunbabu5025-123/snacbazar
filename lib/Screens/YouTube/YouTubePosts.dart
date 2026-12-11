import 'package:flutter/material.dart';
import 'package:youtube_details/youtube_details.dart';

import '../../UserRepository.dart';

class YoutubePosts extends StatefulWidget {
  const YoutubePosts({super.key});

  @override
  State<YoutubePosts> createState() => _YoutubePostsState();
}

class _YoutubePostsState extends State<YoutubePosts> {
  Future<List<PostsModel>>? _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = YouTubeDetails.getInstance
        .fetchPosts(channelId: UserRepository.getYouTubeID()!);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PostsModel>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.red));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              "No posts available",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        final posts = snapshot.data!;

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: posts.length,
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final post = posts[index];
            return _buildPostItem(post);
          },
        );
      },
    );
  }

  Widget _buildPostItem(PostsModel post) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// HEADER - Author Info
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.red.withOpacity(0.1),
              child: Text(
                post.postInfo.author.characters.first.toUpperCase(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.postInfo.author,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    post.postInfo.publishedTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        /// TEXT CONTENT
        if (post.postInfo.content.isNotEmpty)
          Text(
            post.postInfo.content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.black87,
            ),
          ),

        const SizedBox(height: 12),

        /// MEDIA CONTENT - Image or Video
        if (post.media != null) _buildMediaDisplay(post),

        const SizedBox(height: 12),

        /// FOOTER - Stats Only (Read-only)
        Text(
          "${post.postInfo.likes} likes • ${post.postInfo.comments} comments",
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMediaDisplay(PostsModel post) {
    final isVideo = post.type == "video";

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          Image.network(
            post.media!.thumbnail,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 200,
              color: Colors.grey.shade200,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.grey.shade400, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    "Failed to load image",
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ),
          if (isVideo)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Icon(
                    Icons.play_circle_filled,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
