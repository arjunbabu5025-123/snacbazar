// import 'package:flutter/material.dart';
// import 'package:youtube_player_flutter/youtube_player_flutter.dart';
//
// class YouTubeVideoWidget extends StatefulWidget {
//   final String thumbnailUrl;
//   final String youtubeUrl;
//
//   const YouTubeVideoWidget({
//     super.key,
//     required this.thumbnailUrl,
//     required this.youtubeUrl,
//   });
//
//   @override
//   State<YouTubeVideoWidget> createState() => _YouTubeVideoWidgetState();
// }
//
// class _YouTubeVideoWidgetState extends State<YouTubeVideoWidget> {
//   late YoutubePlayerController _controller;
//   bool _isPlaying = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     final videoId = YoutubePlayer.convertUrlToId(widget.youtubeUrl)!;
//
//     _controller = YoutubePlayerController(
//       initialVideoId: videoId,
//       flags: const YoutubePlayerFlags(
//         autoPlay: true,
//         loop: false,
//         mute: false,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return _isPlaying
//         ? YoutubePlayer(
//       controller: _controller,
//       showVideoProgressIndicator: true,
//       progressColors: const ProgressBarColors(
//         playedColor: Colors.red,
//         handleColor: Colors.redAccent,
//       ),
//     )
//         : GestureDetector(
//       onTap: () {
//         setState(() {
//           _isPlaying = true;
//           _controller.play();
//         });
//       },
//       child: Stack(
//         children: [
//           // Thumbnail
//           Container(
//             height: 220,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               image: DecorationImage(
//                 image: NetworkImage(widget.thumbnailUrl),
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//
//           // Play Button
//           Positioned.fill(
//             child: Align(
//               alignment: Alignment.center,
//               child: Container(
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.play_arrow,
//                   color: Colors.white,
//                   size: 40,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
// }
