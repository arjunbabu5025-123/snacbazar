import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/bittudev.dart';
import '../CustomHelperClass/DecorationFuntion.dart';
import '../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import 'Model/chatModel.dart';

class Chatlistpage extends StatefulWidget {
  const Chatlistpage({super.key});

  @override
  State<Chatlistpage> createState() => _ChatlistpageState();
}

class _ChatlistpageState extends State<Chatlistpage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        Provider.of<UserProvider>(context, listen: false).chatListFun();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UserProvider>(context);
    final List<MessageModel>? chatList = provider.chatList;

    if (chatList != null && chatList.isNotEmpty) {
      chatList.sort((a, b) {
        final aDate = DateTime.tryParse(a.timestamp ?? "") ?? DateTime(1970);
        final bDate = DateTime.tryParse(b.timestamp ?? "") ?? DateTime(1970);
        return bDate.compareTo(aDate); // ✅ Latest first
      });
    }

    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: appMainVerticalGradient,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 5, top: 5),
              child: Text(
                'Chats',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Chat list
            Expanded(
              child: (chatList == null || chatList.isEmpty)
                  ? const Center(child: Text('No Chats Found'))
                  : ListView.builder(
                      itemCount: chatList.length,
                      itemBuilder: (context, index) {
                        final chat = chatList[index];
                        return _buildChatTile(chat, () {
                          Get.toNamed(
                            '/chat',
                            arguments: {"/chatData": chat},
                          );
                        });
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTile(MessageModel chat, VoidCallback onTap) {
    final bool isSelf = chat.senderId == UserRepository.getSUID();
    final int unreadCount = int.tryParse(chat.count ?? "0") ?? 0;
    final bool isUnread = chat.isRead == "0";

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            // **** Avatar with gradient ring ****
            Container(
              padding: const EdgeInsets.all(2.3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.blueAccent.withOpacity(0.9),
                    Colors.purpleAccent.withOpacity(0.9),
                  ],
                ),
              ),
              child: CircleAvatar(
                radius: 23,
                backgroundColor: Colors.grey.shade200,
                child: const Icon(Icons.person, color: Colors.black54),
              ),
            ),
            const SizedBox(width: 14),

            // **** Chat Details (Name) ****
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSelf
                        ? (chat.businessName ?? "Business")
                        : (chat.senderName ?? "Unknown"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // **** RIGHT SIDE – TIME + UNREAD BADGE ****
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatChatDate(chat.timestamp.toString()),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 6),
                if (isUnread && unreadCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
