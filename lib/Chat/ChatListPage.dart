import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/bittudev.dart';
import '../CustomHelperClass/DecorationFuntion.dart';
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
    final List<MessageModel> chatList = provider.chatList;

    if (chatList.isNotEmpty) {
      chatList.sort((a, b) {
        final aDate = DateTime.tryParse(a.timestamp ?? "") ?? DateTime(1970);
        final bDate = DateTime.tryParse(b.timestamp ?? "") ?? DateTime(1970);
        return bDate.compareTo(aDate); // ✅ Latest first
      });
    }

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'chats'.tr,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            Text(
              'Recent messages',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 70,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Chat list
            Expanded(
              child: (chatList.isEmpty)
                  ? Center(child: Text('no_chats_found'.tr))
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
    final String displayName = isSelf
        ? (chat.businessName ?? "business".tr)
        : (chat.senderName ?? "unknown".tr);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade100, width: 1),
          ),
        ),
        child: Row(
          children: [
            // **** Avatar ****
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isUnread && unreadCount > 0
                          ? const Color(0xFF007BFF)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFFF0F2F5),
                    child: Icon(Icons.person, color: Color(0xFF007BFF), size: 32),
                  ),
                ),
                if (isUnread && unreadCount > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF007BFF),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // **** Name and Message Preview ****
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isUnread && unreadCount > 0
                          ? FontWeight.bold
                          : FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (isSelf)
                        const Icon(Icons.done_all, size: 16, color: Colors.grey),
                    ],
                  ),
                ],
              ),
            ),

            // **** Time and Unread Count ****
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatChatDate(chat.timestamp.toString()),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isUnread && unreadCount > 0
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isUnread && unreadCount > 0
                        ? const Color(0xFF007BFF)
                        : Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 8),
                if (isUnread && unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF007BFF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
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
