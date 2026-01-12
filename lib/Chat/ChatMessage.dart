import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import '../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../UserRepository.dart';
import 'ChatProvider.dart';
import 'Model/InserChat.dart';
import 'Model/chatModel.dart';
import 'Message.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late MessageModel adSet;
  bool _initialized = false;
  Timer? _chatRefreshTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final arguments = Get.arguments as Map? ?? {};
      adSet = arguments['/chatData'] as MessageModel;

      final provider = Provider.of<ChatProvider>(context, listen: false);
      provider
          .chatMessage(adSet.senderId!, adSet.receiverId!, adSet.businessId!)
          .then((_) {
        provider.scrollToBottom();
      });
      _startAutoRefresh(provider);

      _initialized = true;
    }
  }

  @override
  void dispose() {
    _chatRefreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh(ChatProvider provider) {
    int previousLength = provider.messages.length;

    _chatRefreshTimer?.cancel();
    _chatRefreshTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      await provider.chatMessageUpdate(
          adSet.senderId!, adSet.receiverId!, adSet.businessId!);

      // Only scroll if new messages came in
      if (mounted && provider.messages.length > previousLength) {
        previousLength = provider.messages.length;
        provider.scrollToBottom();
      }
    });
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    try {
      final dt = DateTime.parse(timestamp);
      return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final myUserId = UserRepository.getSUID();
    bool head = adSet.senderId == myUserId;
    return Scaffold(
      appBar: buildChatAppBar(
          context: context,
          userName: head
              ? adSet.businessName.toString()
              : adSet.senderName.toString()),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: chatProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : chatProvider.messages.isEmpty
                      ? Center(child: Text("no_messages_found".tr))
                      : ListView.builder(
                          controller: chatProvider.scrollController,
                          padding: const EdgeInsets.all(12),
                          itemCount: chatProvider.messages.length,
                          itemBuilder: (context, index) {
                            final msg = chatProvider.messages[index];
                            final isMe = msg.roleId == myUserId;

                            // Check date change
                            String currentDate = formatChatDate(msg.timestamp);
                            String? prevDate;
                            if (index > 0) {
                              prevDate = formatChatDate(
                                  chatProvider.messages[index - 1].timestamp);
                            }

                            bool showHeader = currentDate != prevDate;

                            return Column(
                              children: [
                                if (showHeader)
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade400,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          currentDate,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12),
                                        ),
                                      ),
                                    ),
                                  ),

                                // ✅ Actual message bubble
                                Align(
                                  alignment: isMe
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                              0.7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isMe
                                          ? Colors.blueAccent
                                          : Colors.grey.shade300,
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(16),
                                        topRight: const Radius.circular(16),
                                        bottomLeft:
                                            Radius.circular(isMe ? 16 : 0),
                                        bottomRight:
                                            Radius.circular(isMe ? 0 : 16),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: isMe
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          msg.messageText,
                                          style: TextStyle(
                                            color: isMe
                                                ? Colors.white
                                                : Colors.black87,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formatTime(msg
                                              .timestamp), // hh:mm दिखाने वाला function
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isMe
                                                ? Colors.white70
                                                : Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
            ),
            _buildMessageInput(chatProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(ChatProvider chatProvider) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: chatProvider.messageController,
                textInputAction: TextInputAction.send,
                decoration: InputDecoration(
                  hintText: 'typeMess'.tr,
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.blueAccent),
              onPressed: () async {
                final text = chatProvider.messageController.text.trim();
                if (text.isEmpty) return;

                // ✅ Get current logged-in user's srankId
                final srankId = UserRepository.getSUID();

                // ✅ Sender = current user
                final senderId = srankId;

                // ✅ Receiver logic (same as JS)
                final receiverId = (srankId == adSet.receiverId)
                    ? adSet.senderId
                    : adSet.receiverId;

                // ✅ roleId = srankId (same as JS function)
                final roleId = srankId;

                final message = ChatMessageModel(
                  businessName: adSet.businessName!,
                  senderId: senderId!,
                  receiverId: receiverId!,
                  messageText: text,
                  businessId: adSet.businessId!,
                  roleId: roleId!,
                );

                final response = await SrankBazaar.chatSendMessage(message);

                if (response?.statusCode == 200) {
                  chatProvider.messageController.clear();
                  await chatProvider.chatMessage(
                    senderId,
                    receiverId,
                    adSet.businessId!,
                  );
                  chatProvider.scrollToBottom();
                  Provider.of<UserProvider>(context, listen: false)
                      .chatListFun();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String formatChatDate(String timestamp) {
    final now = DateTime.now();
    final msgDate = DateTime.parse(timestamp);

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDay = DateTime(msgDate.year, msgDate.month, msgDate.day);

    if (msgDay == today) {
      return "today".tr;
    } else if (msgDay == yesterday) {
      return "yesterday".tr;
    } else {
      // ✅ महीने को "Jan, Feb, ..." फॉर्मेट में दिखाना
      return DateFormat("d MMM yyyy").format(msgDate);
    }
  }
}
