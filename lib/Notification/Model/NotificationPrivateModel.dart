class AppNotification {
  final String message;
  final String type;

  AppNotification({
    required this.message,
    required this.type,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      message: json['message'] ?? '',
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'type': type,
    };
  }
}

class AppNotificationResponse {
  final int notificationCount;
  final List<AppNotification> notifications;

  AppNotificationResponse({
    required this.notificationCount,
    required this.notifications,
  });

  factory AppNotificationResponse.fromJson(Map<String, dynamic> json) {
    return AppNotificationResponse(
      notificationCount: json['notification_count'] ?? 0,
      notifications: (json['notifications'] as List<dynamic>)
          .map((item) => AppNotification.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_count': notificationCount,
      'notifications': notifications.map((n) => n.toJson()).toList(),
    };
  }
}
