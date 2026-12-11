class MessageModel {
  final String? id;
  final String? messageId;
  final String? senderId;
  final String? senderName;
  final String? receiverId;
  final String? receiverName;
  final String? businessId;
  final String? businessName;
  final String? roleId;
  final String? timestamp;
  final String? isRead; // "0" / "1"
  final String? count; // kept as String for flexibility
  final String? time;

  const MessageModel({
    this.id,
    this.messageId,
    this.senderId,
    this.senderName,
    this.receiverId,
    this.receiverName,
    this.businessId,
    this.businessName,
    this.roleId,
    this.timestamp,
    this.isRead,
    this.count,
    this.time,
  });

  /// Deserialize from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id']?.toString(),
      messageId: json['message_id']?.toString(),
      senderId: json['sender_id']?.toString(),
      senderName: json['sender_name']?.toString(),
      receiverId: json['receiver_id']?.toString(),
      receiverName: json['receiver_name']?.toString(),
      businessId: json['business_id']?.toString(),
      businessName: json['business_name']?.toString(),
      roleId: json['role_id']?.toString(),
      timestamp: json['timestamp']?.toString(),
      isRead: json['is_read']?.toString(),
      count: json['count']?.toString(),
      time: json['time']?.toString(),
    );
  }

  /// Serialize to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message_id': messageId,
      'sender_id': senderId,
      'sender_name': senderName,
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'business_id': businessId,
      'business_name': businessName,
      'role_id': roleId,
      'timestamp': timestamp,
      'is_read': isRead,
      'count': count,
      'time': time,
    };
  }

  /// For immutability and easy updates
  MessageModel copyWith({
    String? id,
    String? messageId,
    String? senderId,
    String? senderName,
    String? receiverId,
    String? receiverName,
    String? businessId,
    String? businessName,
    String? roleId,
    String? timestamp,
    String? isRead,
    String? count,
    String? time,
  }) {
    return MessageModel(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      receiverId: receiverId ?? this.receiverId,
      receiverName: receiverName ?? this.receiverName,
      businessId: businessId ?? this.businessId,
      businessName: businessName ?? this.businessName,
      roleId: roleId ?? this.roleId,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      count: count ?? this.count,
      time: time ?? this.time,
    );
  }

  /// Equality override (useful for Provider/Bloc state)
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MessageModel &&
        other.id == id &&
        other.messageId == messageId &&
        other.senderId == senderId &&
        other.receiverId == receiverId &&
        other.businessId == businessId &&
        other.roleId == roleId &&
        other.timestamp == timestamp &&
        other.messageId == messageId;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      messageId.hashCode ^
      senderId.hashCode ^
      receiverId.hashCode ^
      businessId.hashCode ^
      roleId.hashCode ^
      timestamp.hashCode;

  /// Debug print
  @override
  String toString() =>
      'MessageModel(senderId: $senderId, receiverId: $receiverId, text: $messageId, time: $timestamp)';
}
