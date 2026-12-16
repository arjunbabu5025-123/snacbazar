// import 'package:flutter/material.dart';
// import 'package:youtube_player_flutter/youtube_player_flutter.dart';
//
// class MyYouTubePlayer extends StatefulWidget {
//   final String videoLink;
//
//   MyYouTubePlayer({required this.videoLink});
//
//   @override
//   _MyYouTubePlayerState createState() => _MyYouTubePlayerState();
// }
//
// class _MyYouTubePlayerState extends State<MyYouTubePlayer> {
//   late YoutubePlayerController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     String? videoId = YoutubePlayer.convertUrlToId(widget.videoLink);
//
//     if (videoId == null) {
//       videoId = 'dQw4w9WgXcQ'; // Default video ID
//     }
//
//     _controller = YoutubePlayerController(
//       initialVideoId: videoId,
//       flags: YoutubePlayerFlags(
//         autoPlay: true,
//         mute: false,
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose(); // Dispose the controller first
//     super.dispose(); // Then call super.dispose()
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('YouTube Video Player')),
//       body: Padding(
//         padding: const EdgeInsets.all(8.0), // Add some padding
//         child: Column(
//           children: [
//             YoutubePlayer(
//               controller: _controller,
//               showVideoProgressIndicator: true,
//               onReady: () {
//
//                ('Player is ready.');
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:srankbazaar/UserRepository.dart';
import 'package:srankbazaar/service/api_client.dart';

class UserMessage extends StatefulWidget {
  const UserMessage({super.key});

  @override
  State<UserMessage> createState() => _UserMessageState();
}

class _UserMessageState extends State<UserMessage> {
  late StreamController<List<dynamic>> _messageStreamController;
  // late Timer _timer;

  @override
  void initState() {
    _messageStreamController = StreamController<List<dynamic>>();
    // _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
    //   _refreshData();
    // });
    _refreshData();
    super.initState();
  }

  Future<void> _refreshData() async {
    try {
      var newMessages = await receiveChatData();
      _messageStreamController.add(newMessages);
    } catch (error) {
      // Handle error
    }
  }

  Future<List<dynamic>> receiveChatData() async {
    Map<String, dynamic> data = {
      "srank_id": UserRepository.getSUID(),
    };
    String jsonData = jsonEncode(data);
    String apiUrl = 'https://srankbazaar.com/API/chatuser_list.php';

    try {
      final response = await ApiClient.instance.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonData,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        data.sort((a, b) {
          final timeA = DateTime.tryParse(a['time']?.toString() ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0);
          final timeB = DateTime.tryParse(b['time']?.toString() ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0);
          return timeB.compareTo(timeA);
        });

        return data;
      } else {
        throw Exception(
            'Failed to send data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDFF7FF),
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text('Messages'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Column(
          children: [
            Expanded(
              // Wrap the ListView with Expanded to prevent overflow
              child: StreamBuilder<List<dynamic>>(
                stream: _messageStreamController.stream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else if (snapshot.data == null || snapshot.data!.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Card(
                        elevation: 4,
                        child: SizedBox(
                          height: 100,
                          child: Center(child: Text('No conversation')),
                        ),
                      ),
                    );
                  } else {
                    final List<dynamic> messages = snapshot.data!;
                    return ListView.builder(
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final Map<String, dynamic> message = messages[index];
                        final senderName = message['sender_name'];
                        final roleId = message['role_id'];
                        final BusinessName = message['business_name'];
                        final Count = message['count'];
                        final bool isSender = roleId == "Utils.Userid";
                        return InkWell(
                          onTap: () {
                            if (isSender) {
                              setState(() {});
                            } else {
                              setState(() {});
                            }
                          },
                          child: Card(
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(
                                color: Colors.blue,
                                width: 1.0,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            color: Colors.white,
                            elevation: 2,
                            child: ListTile(
                              title: Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: CircleAvatar(
                                      backgroundColor: Colors.black,
                                      child: Text(
                                        isSender
                                            ? BusinessName[0].toUpperCase()
                                            : senderName[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(isSender ? BusinessName : '$senderName'),
                                  Expanded(child: Container()),
                                  if (Count != '0' && Count != null)
                                    Container(
                                      height: 14,
                                      width: 14,
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Center(
                                          child: Text(
                                            Count,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 8,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(left: 50.0),
                                child: Text(
                                  isSender
                                      ? ''
                                      : 'Business Name :- $BusinessName',
                                  style: const TextStyle(
                                    fontFamily: 'LibreCaslon',
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
