// ChatPage.dart (FULL REPLACEMENT)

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
  MessageModel? adSet;
  Timer? _chatRefreshTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final args = Get.arguments as Map? ?? {};
      final data = args['/chatData'] as MessageModel?;
      if (data == null) return;

      adSet = data;

      final provider = Provider.of<ChatProvider>(context, listen: false);

      await provider.chatMessage(
        data.senderId!,
        data.receiverId!,
        data.businessId!,
      );

      provider.scrollToBottom();
      _startAutoRefresh(provider, data);
      setState(() {});
    });
  }

  void _startAutoRefresh(ChatProvider provider, MessageModel data) {
    int previousLength = provider.messages.length;

    _chatRefreshTimer?.cancel();
    _chatRefreshTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      await provider.chatMessageUpdate(
        data.senderId!,
        data.receiverId!,
        data.businessId!,
      );

      if (mounted && provider.messages.length > previousLength) {
        previousLength = provider.messages.length;
        provider.scrollToBottom();
      }
    });
  }

  @override
  void dispose() {
    _chatRefreshTimer?.cancel();
    super.dispose();
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    final dt = DateTime.parse(timestamp);
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    if (adSet == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final data = adSet!;
    final chatProvider = Provider.of<ChatProvider>(context);
    final myUserId = UserRepository.getSUID();
    final head = data.senderId == myUserId;

    return Scaffold(
      appBar: buildChatAppBar(
        context: context,
        userName: head
            ? data.businessName.toString()
            : data.senderName.toString(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: chatProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                controller: chatProvider.scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: chatProvider.messages.length,
                itemBuilder: (context, index) {
                  final msg = chatProvider.messages[index];
                  final isMe = msg.roleId == myUserId;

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
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                currentDate,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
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
                            MediaQuery.of(context).size.width * 0.7,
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
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTime(msg.timestamp),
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
            _buildMessageInput(chatProvider, data),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(ChatProvider chatProvider, MessageModel data) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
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

              final srankId = UserRepository.getSUID();
              final receiverId = (srankId == data.receiverId)
                  ? data.senderId
                  : data.receiverId;

              final message = ChatMessageModel(
                businessName: data.businessName!,
                senderId: srankId!,
                receiverId: receiverId!,
                messageText: text,
                businessId: data.businessId!,
                roleId: srankId!,
              );

              final response = await SrankBazaar.chatSendMessage(message);

              if (response?.statusCode == 200) {
                chatProvider.messageController.clear();
                await chatProvider.chatMessage(
                  srankId,
                  receiverId,
                  data.businessId!,
                );
                chatProvider.scrollToBottom();
                Provider.of<UserProvider>(context, listen: false)
                    .chatListFun();
              }
            },
          ),
        ],
      ),
    );
  }

  String formatChatDate(String timestamp) {
    final now = DateTime.now();
    final msgDate = DateTime.parse(timestamp);

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDay = DateTime(msgDate.year, msgDate.month, msgDate.day);

    if (msgDay == today) return "today".tr;
    if (msgDay == yesterday) return "yesterday".tr;

    return DateFormat("d MMM yyyy").format(msgDate);
  }
}