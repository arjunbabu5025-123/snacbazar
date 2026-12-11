import 'dart:convert';

WeatherModel weatherModelFromJson(String str) =>
    WeatherModel.fromJson(json.decode(str));

String weatherModelToJson(WeatherModel data) => json.encode(data.toJson());

class WeatherModel {
  double latitude;
  double longitude;
  double generationtimeMs;
  int utcOffsetSeconds;
  String timezone;
  String timezoneAbbreviation;
  double elevation;
  Units currentUnits;
  Current currentWeather; // Fixed: current_weather
  Units hourlyUnits;
  Hourly hourly;

  WeatherModel({
    required this.latitude,
    required this.longitude,
    required this.generationtimeMs,
    required this.utcOffsetSeconds,
    required this.timezone,
    required this.timezoneAbbreviation,
    required this.elevation,
    required this.currentUnits,
    required this.currentWeather,
    required this.hourlyUnits,
    required this.hourly,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
        latitude: (json["latitude"]?.toDouble() ?? 0.0),
        longitude: (json["longitude"]?.toDouble() ?? 0.0),
        generationtimeMs: (json["generationtime_ms"]?.toDouble() ?? 0.0),
        utcOffsetSeconds: json["utc_offset_seconds"] ?? 0,
        timezone: json["timezone"] ?? '',
        timezoneAbbreviation: json["timezone_abbreviation"] ?? '',
        elevation: (json["elevation"]?.toDouble() ?? 0.0),
        currentUnits: Units.fromJson(json["current_weather_units"] ?? {}),
        currentWeather: Current.fromJson(json["current_weather"] ?? {}),
        hourlyUnits: Units.fromJson(json["hourly_units"] ?? {}),
        hourly: Hourly.fromJson(json["hourly"] ?? {}),
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
        "generationtime_ms": generationtimeMs,
        "utc_offset_seconds": utcOffsetSeconds,
        "timezone": timezone,
        "timezone_abbreviation": timezoneAbbreviation,
        "elevation": elevation,
        "current_weather_units": currentUnits.toJson(),
        "current_weather": currentWeather.toJson(),
        "hourly_units": hourlyUnits.toJson(),
        "hourly": hourly.toJson(),
      };
}

class Current {
  final String time;
  final int interval;
  final double temperature;
  final double windSpeed;
  final int windDirection;
  final int isDay; // 1 = day, 0 = night
  final int weatherCode;

  Current({
    required this.time,
    required this.interval,
    required this.temperature,
    required this.windSpeed,
    required this.windDirection,
    required this.isDay,
    required this.weatherCode,
  });

  factory Current.fromJson(Map<String, dynamic> json) {
    return Current(
      time: json['time']?.toString() ?? '',
      interval: (json['interval'] as num?)?.toInt() ?? 0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      windSpeed: (json['windspeed'] as num?)?.toDouble() ?? 0.0,
      windDirection: (json['winddirection'] as num?)?.toInt() ?? 0,
      isDay: (json['is_day'] as num?)?.toInt() ?? 1,
      weatherCode: (json['weathercode'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'interval': interval,
      'temperature': temperature,
      'windspeed': windSpeed,
      'winddirection': windDirection,
      'is_day': isDay,
      'weathercode': weatherCode,
    };
  }
}

class Units {
  String time;
  String? interval;
  String temperature2M;
  String windSpeed10M;
  String? relativeHumidity2M;

  Units({
    required this.time,
    this.interval,
    required this.temperature2M,
    required this.windSpeed10M,
    this.relativeHumidity2M,
  });

  factory Units.fromJson(Map<String, dynamic> json) => Units(
        time: json["time"] ?? '',
        interval: json["interval"],
        temperature2M: json["temperature_2m"]?.toString() ?? '',
        windSpeed10M: json["wind_speed_10m"]?.toString() ?? '',
        relativeHumidity2M: json["relative_humidity_2m"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "time": time,
        "interval": interval,
        "temperature_2m": temperature2M,
        "wind_speed_10m": windSpeed10M,
        "relative_humidity_2m": relativeHumidity2M,
      };
}

class Hourly {
  List<String> time;
  List<double> temperature2M;
  List<int> relativeHumidity2M;
  List<double> windSpeed10M;

  Hourly({
    required this.time,
    required this.temperature2M,
    required this.relativeHumidity2M,
    required this.windSpeed10M,
  });

  factory Hourly.fromJson(Map<String, dynamic> json) => Hourly(
        time: json["time"] != null
            ? List<String>.from(json["time"].map((x) => x.toString()))
            : [],
        temperature2M: json["temperature_2m"] != null
            ? List<double>.from(
                json["temperature_2m"].map((x) => (x?.toDouble() ?? 0.0)))
            : [],
        relativeHumidity2M: json["relative_humidity_2m"] != null
            ? List<int>.from(
                json["relative_humidity_2m"].map((x) => (x?.toInt() ?? 0)))
            : [],
        windSpeed10M: json["wind_speed_10m"] != null
            ? List<double>.from(
                json["wind_speed_10m"].map((x) => (x?.toDouble() ?? 0.0)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "time": List<dynamic>.from(time.map((x) => x)),
        "temperature_2m": List<dynamic>.from(temperature2M.map((x) => x)),
        "relative_humidity_2m":
            List<dynamic>.from(relativeHumidity2M.map((x) => x)),
        "wind_speed_10m": List<dynamic>.from(windSpeed10M.map((x) => x)),
      };
}
