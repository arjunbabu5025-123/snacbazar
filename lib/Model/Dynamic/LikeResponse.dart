class LikeResponse {
  final String status;
  final String message;
  final int likeCount;
  final bool likedByMe;

  LikeResponse({
    required this.status,
    required this.message,
    required this.likeCount,
    required this.likedByMe,
  });

  factory LikeResponse.fromJson(Map<String, dynamic> json) {
    return LikeResponse(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      likeCount: json['like_count'] ?? 0,
      likedByMe: json['liked_by_me'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "message": message,
      "like_count": likeCount,
      "liked_by_me": likedByMe,
    };
  }
}
