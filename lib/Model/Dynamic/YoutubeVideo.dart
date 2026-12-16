class ScheduledVideo {
  final String id;
  final String videoId;
  final String videoName;
  final String videoLink;
  final String? stateId;
  final String? stateName;
  final String? districtId;
  final String? districtName;
  final DateTime scheduleTime;
  final String? scheduleLimit;
  final DateTime createdAt;

  ScheduledVideo({
    required this.id,
    required this.videoId,
    required this.videoName,
    required this.videoLink,
    this.stateId,
    this.stateName,
    this.districtId,
    this.districtName,
    required this.scheduleTime,
    this.scheduleLimit,
    required this.createdAt,
  });

  factory ScheduledVideo.fromJson(Map<String, dynamic> json) {
    return ScheduledVideo(
      id: json['id'].toString(),
      videoId: json['video_id'],
      videoName: json['video_name'],
      videoLink: json['video_link'],
      stateId: json['state_id'],
      stateName: json['state_name'],
      districtId: json['district_id'],
      districtName: json['district_name'],
      scheduleTime: DateTime.tryParse(json['schedule_time']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      scheduleLimit: json['schedule_limit'],
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class NormalVideo {
  final String id;
  final String videoId;
  final String videoName;
  final String videoLink;
  final String? stateId;
  final String? stateName;
  final String? districtId;
  final String? districtName;
  final DateTime? scheduleTime;
  final String? scheduleLimit;
  final DateTime createdAt;

  NormalVideo({
    required this.id,
    required this.videoId,
    required this.videoName,
    required this.videoLink,
    this.stateId,
    this.stateName,
    this.districtId,
    this.districtName,
    this.scheduleTime,
    this.scheduleLimit,
    required this.createdAt,
  });

  factory NormalVideo.fromJson(Map<String, dynamic> json) {
    return NormalVideo(
      id: json['id'].toString(),
      videoId: json['video_id'],
      videoName: json['video_name'],
      videoLink: json['video_link'],
      stateId: json['state_id'],
      stateName: json['state_name'],
      districtId: json['district_id'],
      districtName: json['district_name'],
      scheduleTime: json['schedule_time'] != null
          ? DateTime.tryParse(json['schedule_time'].toString())
          : null,
      scheduleLimit: json['schedule_limit'],
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class VideoResponse {
  final List<ScheduledVideo> scheduledVideos;
  final List<NormalVideo> normalVideos;

  VideoResponse({required this.scheduledVideos, required this.normalVideos});

  factory VideoResponse.fromJson(Map<String, dynamic> json) {
    var scheduledVideosJson = json['scheduled_videos'] as List;
    var normalVideosJson = json['normal_videos'] as List;

    return VideoResponse(
      scheduledVideos: scheduledVideosJson
          .map((videoJson) => ScheduledVideo.fromJson(videoJson))
          .toList(),
      normalVideos: normalVideosJson
          .map((videoJson) => NormalVideo.fromJson(videoJson))
          .toList(),
    );
  }
}
