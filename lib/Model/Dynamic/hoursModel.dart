class BusinessTiming {
  final String id;
  final String businessId;
  final String? monStatus;
  final String? tueStatus;
  final String? wedStatus;
  final String? thurStatus;
  final String? friStatus;
  final String? satStatus;
  final String? sunStatus;

  final String? monOpen;
  final String? tueOpen;
  final String? wedOpen;
  final String? thurOpen;
  final String? friOpen;
  final String? satOpen;
  final String? sunOpen;

  final String? monClose;
  final String? tueClose;
  final String? wedClose;
  final String? thurClose;
  final String? friClose;
  final String? satClose;
  final String? sunClose;

  final String? customTime;
  final DateTime createDate;

  BusinessTiming({
    required this.id,
    required this.businessId,
    this.monStatus,
    this.tueStatus,
    this.wedStatus,
    this.thurStatus,
    this.friStatus,
    this.satStatus,
    this.sunStatus,
    this.monOpen,
    this.tueOpen,
    this.wedOpen,
    this.thurOpen,
    this.friOpen,
    this.satOpen,
    this.sunOpen,
    this.monClose,
    this.tueClose,
    this.wedClose,
    this.thurClose,
    this.friClose,
    this.satClose,
    this.sunClose,
    this.customTime,
    required this.createDate,
  });

  factory BusinessTiming.fromJson(Map<String, dynamic> json) {
    return BusinessTiming(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      monStatus: json['mon_open_close_twentyfour'],
      tueStatus: json['tue_open_close_twenty'],
      wedStatus: json['wed_open_close_twenty'],
      thurStatus: json['thur_open_close_twenty'],
      friStatus: json['fri_open_close_twenty'],
      satStatus: json['sat_open_close_twenty'],
      sunStatus: json['sun_open_close_twenty'],
      monOpen: json['mon_opentime'],
      tueOpen: json['tue_opentime'],
      wedOpen: json[
          'web_opentime'], // "web_opentime" in your JSON — assumed to be "wed_opentime"
      thurOpen: json['thur_opentime'],
      friOpen: json['fri_opentime'],
      satOpen: json['sat_opentime'],
      sunOpen: json['sun_opentime'],
      monClose: json['mon_closetime'],
      tueClose: json['tue_closetime'],
      wedClose: json['wed_closetime'],
      thurClose: json['thur_closetime'],
      friClose: json['fri_closetime'],
      satClose: json['sat_closetime'],
      sunClose: json['sun_closetime'],
      customTime: json['twentyhour_customtime'],
      createDate: DateTime.tryParse(json['createDate']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'mon_open_close_twentyfour': monStatus,
      'tue_open_close_twenty': tueStatus,
      'wed_open_close_twenty': wedStatus,
      'thur_open_close_twenty': thurStatus,
      'fri_open_close_twenty': friStatus,
      'sat_open_close_twenty': satStatus,
      'sun_open_close_twenty': sunStatus,
      'mon_opentime': monOpen,
      'tue_opentime': tueOpen,
      'web_opentime': wedOpen,
      'thur_opentime': thurOpen,
      'fri_opentime': friOpen,
      'sat_opentime': satOpen,
      'sun_opentime': sunOpen,
      'mon_closetime': monClose,
      'tue_closetime': tueClose,
      'wed_closetime': wedClose,
      'thur_closetime': thurClose,
      'fri_closetime': friClose,
      'sat_closetime': satClose,
      'sun_closetime': sunClose,
      'twentyhour_customtime': customTime,
      'createDate': createDate.toIso8601String(),
    };
  }
}
