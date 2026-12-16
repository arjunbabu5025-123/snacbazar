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

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  static final DateFormat _dateFormat = DateFormat("d MMM yyyy");

  MessageModel? adSet;
  Timer? _chatRefreshTimer;
  bool _isPolling = false;
  bool _isAppActive = true;
  final Map<String, String> _cachedDates = {};
  final Map<String, String> _cachedTimes = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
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
      if (!mounted) return;

      provider.scrollToBottom();
      _startAutoRefresh(provider, data);
      setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_isAppActive == active) return;
    _isAppActive = active;
    if (!_isAppActive) {
      _chatRefreshTimer?.cancel();
      _chatRefreshTimer = null;
    } else if (mounted && adSet != null) {
      final provider = Provider.of<ChatProvider>(context, listen: false);
      _startAutoRefresh(provider, adSet!);
    }
  }

  void _startAutoRefresh(ChatProvider provider, MessageModel data) {
    int previousLength = provider.messages.length;

    _chatRefreshTimer?.cancel();
    _chatRefreshTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!mounted || !_isAppActive || _isPolling) return;
      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      if (!isCurrentRoute) return;

      _isPolling = true;
      try {
        await provider.chatMessageUpdate(
          data.senderId!,
          data.receiverId!,
          data.businessId!,
        );

        if (mounted && provider.messages.length > previousLength) {
          previousLength = provider.messages.length;
          provider.scrollToBottom();
        }
      } finally {
        _isPolling = false;
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chatRefreshTimer?.cancel();
    super.dispose();
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    return _cachedTimes.putIfAbsent(timestamp, () {
      final dt = DateTime.tryParse(timestamp);
      if (dt == null) return '';
      return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    });
  }

  @override
  Widget build(BuildContext context) {
    if (adSet == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final data = adSet!;
    final chatProviderReader = Provider.of<ChatProvider>(context, listen: false);
    final myUserId = UserRepository.getSUID();
    final head = data.senderId == myUserId;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: buildChatAppBar(
        context: context,
        userName: head ? data.businessName.toString() : data.senderName.toString(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Consumer<ChatProvider>(
                builder: (context, chatProvider, _) {
                  if (chatProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView.builder(
                    controller: chatProvider.scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final msg = chatProvider.messages[index];
                      final isMe = msg.roleId == myUserId;

                      final String currentDate = formatChatDate(msg.timestamp);
                      String? prevDate;
                      if (index > 0) {
                        prevDate =
                            formatChatDate(chatProvider.messages[index - 1].timestamp);
                      }

                      final bool showHeader = currentDate != prevDate;

                      return Column(
                        key: ValueKey('${msg.timestamp}_$index'),
                        children: [
                          if (showHeader)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    currentDate,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          _buildMessageBubble(msg, isMe),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            _buildMessageInput(chatProviderReader, data),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF007BFF) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.messageText,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black87,
                fontSize: 15,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(msg.timestamp),
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : Colors.black45,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    size: 14,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(ChatProvider chatProvider, MessageModel data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: chatProvider.messageController,
                textInputAction: TextInputAction.send,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'typeMess'.tr,
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () async {
              final text = chatProvider.messageController.text.trim();
              if (text.isEmpty) return;

              final srankId = UserRepository.getSUID();
              final receiverId = (srankId == data.receiverId) ? data.senderId : data.receiverId;

              final message = ChatMessageModel(
                businessName: data.businessName!,
                senderId: srankId!,
                receiverId: receiverId!,
                messageText: text,
                businessId: data.businessId!,
                roleId: srankId,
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
                if (mounted) {
                  Provider.of<UserProvider>(context, listen: false).chatListFun();
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF007BFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  String formatChatDate(String timestamp) {
    return _cachedDates.putIfAbsent(timestamp, () {
      final now = DateTime.now();
      final msgDate = DateTime.tryParse(timestamp);
      if (msgDate == null) return '';

      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final msgDay = DateTime(msgDate.year, msgDate.month, msgDate.day);

      if (msgDay == today) return "today".tr;
      if (msgDay == yesterday) return "yesterday".tr;

      return _dateFormat.format(msgDate);
    });
  }
}