class WeatherModel {
  // ================= EXISTING FIELDS =================
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String weatherCondition;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final DateTime sunrise;
  final DateTime sunset;
  final int visibility;
  final double minTemperature;
  final double maxTemperature;
  final bool isDayTime;

  // ================= NEW FREE API FIELDS =================

  /// Extra weather info
  final String weatherDescription;
  final String weatherIcon;

  /// Wind details
  final int windDegree;
  final double windGust;

  /// Clouds
  final int cloudiness;

  /// Location
  final String countryCode;
  final double latitude;
  final double longitude;
  final int timezoneOffset;

  /// Rain / Snow
  final double rainVolume1h;
  final double snowVolume1h;

  /// Observation time
  final DateTime observationTime;

  WeatherModel({
    // ===== existing =====
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.weatherCondition,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.sunrise,
    required this.sunset,
    required this.visibility,
    required this.minTemperature,
    required this.maxTemperature,
    required this.isDayTime,

    // ===== new =====
    required this.weatherDescription,
    required this.weatherIcon,
    required this.windDegree,
    required this.windGust,
    required this.cloudiness,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffset,
    required this.rainVolume1h,
    required this.snowVolume1h,
    required this.observationTime,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final sys = json['sys'] ?? {};
    final main = json['main'] ?? {};
    final wind = json['wind'] ?? {};
    final clouds = json['clouds'] ?? {};
    final coord = json['coord'] ?? {};

    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weather = weatherList.isNotEmpty ? weatherList[0] : {};

    /// ================= TIME =================
    final dtTimestamp = (json['dt'] ?? 0) * 1000;
    final observationTime =
        DateTime.fromMillisecondsSinceEpoch(dtTimestamp, isUtc: true)
            .toLocal();

    final sunriseTimestamp = (sys['sunrise'] ?? 0) * 1000;
    final sunriseDateTime =
        DateTime.fromMillisecondsSinceEpoch(sunriseTimestamp, isUtc: true)
            .toLocal();

    final sunsetTimestamp = (sys['sunset'] ?? 0) * 1000;
    final sunsetDateTime =
        DateTime.fromMillisecondsSinceEpoch(sunsetTimestamp, isUtc: true)
            .toLocal();

    final isDayTime =
        observationTime.isAfter(sunriseDateTime) &&
        observationTime.isBefore(sunsetDateTime);

    /// ================= RAIN / SNOW =================
    final rain = json['rain'] ?? {};
    final snow = json['snow'] ?? {};

    return WeatherModel(
      // ===== existing fields =====
      cityName: json['name'] ?? '',
      temperature: main['temp']?.toDouble() ?? 0,
      feelsLike: main['feels_like']?.toDouble() ?? 0,
      weatherCondition: weather['main'] ?? '',
      humidity: main['humidity'] ?? 0,
      windSpeed: wind['speed']?.toDouble() ?? 0,
      pressure: main['pressure'] ?? 0,
      sunrise: sunriseDateTime,
      sunset: sunsetDateTime,
      visibility: json['visibility'] ?? 0,
      minTemperature: main['temp_min']?.toDouble() ?? 0,
      maxTemperature: main['temp_max']?.toDouble() ?? 0,
      isDayTime: isDayTime,

      // ===== new fields =====
      weatherDescription: weather['description'] ?? '',
      weatherIcon: weather['icon'] ?? '',
      windDegree: wind['deg'] ?? 0,
      windGust: wind['gust']?.toDouble() ?? 0,
      cloudiness: clouds['all'] ?? 0,
      countryCode: sys['country'] ?? '',
      latitude: coord['lat']?.toDouble() ?? 0,
      longitude: coord['lon']?.toDouble() ?? 0,
      timezoneOffset: json['timezone'] ?? 0,
      rainVolume1h: rain['1h']?.toDouble() ?? 0,
      snowVolume1h: snow['1h']?.toDouble() ?? 0,
      observationTime: observationTime,
    );
  }
}
