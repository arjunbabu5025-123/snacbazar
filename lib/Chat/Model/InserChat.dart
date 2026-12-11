class ChatMessageModel {
  final String businessName;
  final String senderId;
  final String receiverId;
  final String messageText;
  final String businessId;
  final String roleId;

  ChatMessageModel({
    required this.businessName,
    required this.senderId,
    required this.receiverId,
    required this.messageText,
    required this.businessId,
    required this.roleId,
  });

  Map<String, dynamic> toJson() {
    return {
      'business_name': businessName,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message_text': messageText,
      'business_id': businessId,
      'role_id': roleId,
    };
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      businessName: json['business_name'] ?? '',
      senderId: json['sender_id'] ?? '',
      receiverId: json['receiver_id'] ?? '',
      messageText: json['message_text'] ?? '',
      businessId: json['business_id'] ?? '',
      roleId: json['role_id'] ?? '',
    );
  }
}
