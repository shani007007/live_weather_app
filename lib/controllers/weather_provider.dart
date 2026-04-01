import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _currentWeather;
  WeatherModel? get currentWeather => _currentWeather;

  List<WeatherModel> _weeklyForecast = [];
  List<WeatherModel> get weeklyForecast => _weeklyForecast;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchWeeklyForecast(double lat, double lon) async {
    _isLoading = true;
    notifyListeners();

    try {
      final weekly = await _weatherService.fetchWeeklyForecast(lat, lon);

      if (weekly.isNotEmpty) {
        _weeklyForecast = weekly.map((day) {
          final localObservationTime = day.observationTime.add(
            Duration(seconds: day.timezoneOffset),
          );

          final localSunrise = day.sunrise.add(
            Duration(seconds: day.timezoneOffset),
          );
          final localSunset = day.sunset.add(
            Duration(seconds: day.timezoneOffset),
          );

          return WeatherModel(
            cityName: day.cityName,
            temperature: day.temperature,
            feelsLike: day.feelsLike,
            weatherCondition: day.weatherCondition,
            humidity: day.humidity,
            windSpeed: day.windSpeed,
            pressure: day.pressure,
            sunrise: localSunrise,
            sunset: localSunset,
            visibility: day.visibility,
            minTemperature: day.minTemperature,
            maxTemperature: day.maxTemperature,
            isDayTime:
                localObservationTime.isAfter(localSunrise) &&
                localObservationTime.isBefore(localSunset),
            weatherDescription: day.weatherDescription,
            weatherIcon: day.weatherIcon,
            windDegree: day.windDegree,
            windGust: day.windGust,
            cloudiness: day.cloudiness,
            countryCode: day.countryCode,
            latitude: day.latitude,
            longitude: day.longitude,
            timezoneOffset: day.timezoneOffset,
            rainVolume1h: day.rainVolume1h,
            snowVolume1h: day.snowVolume1h,
            observationTime: localObservationTime,
          );
        }).toList();
      } else {
        _weeklyForecast = [];
      }
    } catch (_) {
      _weeklyForecast = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void setCurrentWeather(WeatherModel weather) {
    _currentWeather = weather;
    notifyListeners();
  }
}