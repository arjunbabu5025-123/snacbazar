class ChatDetailModel {
  final List<ChatMessage> messages;
  final String senderId;
  final String receiverId;
  final String businessId;

  ChatDetailModel({
    required this.messages,
    required this.senderId,
    required this.receiverId,
    required this.businessId,
  });

  factory ChatDetailModel.fromJson(Map<String, dynamic> json) {
    return ChatDetailModel(
      messages: (json['messages'] as List)
          .map((msg) => ChatMessage.fromJson(msg))
          .toList(),
      senderId: json['sender_id'] ?? '',
      receiverId: json['receiver_id'] ?? '',
      businessId: json['business_id'] ?? '',
    );
  }
}

class ChatMessage {
  final String messageId;
  final String messageText;
  final String roleId;
  final String timestamp;
  final String isRead;

  ChatMessage({
    required this.messageId,
    required this.messageText,
    required this.roleId,
    required this.timestamp,
    required this.isRead,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      messageId: json['message_id'] ?? '',
      messageText: json['message_text'] ?? '',
      roleId: json['role_id'] ?? '',
      timestamp: json['timestamp'] ?? '',
      isRead: json['is_read'] ?? '0',
    );
  }
}
