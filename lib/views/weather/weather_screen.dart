import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:live_weather_app/controllers/city_management_provider.dart';
import 'package:live_weather_app/controllers/search_provider.dart';
import 'package:live_weather_app/core/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/weather_provider.dart';
import '../../models/weather_model.dart';
import '../city_management/city_management_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late final ValueNotifier<DateTime> _timeNotifier;

  @override
  void initState() {
    super.initState();
    _timeNotifier = ValueNotifier(DateTime.now());

    // update every second
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      _timeNotifier.value = DateTime.now();
      return true;
    });
  }

  @override
  void dispose() {
    _timeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final searchProvider = Provider.of<SearchProvider>(context);
    final cityProvider = Provider.of<CityManagementProvider>(context);

    // 🔥 PRIORITY SYSTEM (VERY IMPORTANT — DO NOT CHANGE ORDER)
    final weather =
        weatherProvider.currentWeather ??
        searchProvider.currentWeather ??
        cityProvider.currentWeather;

    final size = MediaQuery.of(context).size;
    final textColor = AppTheme.getTextColor(weather);

    return DefaultTextStyle(
      style: TextStyle(fontFamily: 'Poppins'),

      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,

        appBar: weather == null
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                toolbarHeight: 60,
                automaticallyImplyLeading: false,
                titleSpacing: 0,
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
                  child: _buildCustomHeader(context, weather),
                ),
              ),

        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                _getBackgroundImage(weather),
                fit: BoxFit.cover,
              ),
            ),

            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      textColor.withOpacity(
                        weather?.isDayTime == true ? 0.2 : 0.1,
                      ),
                      textColor.withOpacity(
                        weather?.isDayTime == true ? 0.1 : 0.7,
                      ),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            if (weather != null)
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
                  child: Column(
                    children: [
                      // _buildCustomHeader(context, weather),
                      SizedBox(height: size.height * 0.09),
                      _buildMainTemperature(weather),
                      SizedBox(height: size.height * 0.026),
                      _buildSunCard(weather),
                      // SizedBox(height: size.height * 0.015),
                      // _buildWeeklyForecast(context, weather),
                      SizedBox(height: size.height * 0.015),
                      _buildLifeIndexGrid(weather),
                      SizedBox(height: size.height * 0.015),
                      _buildAdvancedDetails(weather),
                      SizedBox(height: size.height * 0.04),
                    ],
                  ),
                ),
              )
            else if (weatherProvider.isLoading ||
                searchProvider.isLoading ||
                weather == null)
              Center(child: CircularProgressIndicator(color: textColor))
            else
              Center(
                child: Text(
                  searchProvider.errorMessage ?? "Error",
                  style: TextStyle(color: textColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomHeader(BuildContext context, WeatherModel weather) {
    final textColor = AppTheme.getTextColor(weather);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${weather.cityName}, ${weather.countryCode}",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ValueListenableBuilder<DateTime>(
                valueListenable: _timeNotifier,
                builder: (_, now, __) {
                  final cityTime = now.toUtc().add(
                    Duration(seconds: weather.timezoneOffset),
                  );
                  final time = DateFormat('hh:mm:ss a').format(cityTime);

                  return Text(
                    time,
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Row(
          children: [
            Image.network(
              "https://openweathermap.org/img/wn/${weather.weatherIcon}@2x.png",
              width: 45,
            ),
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CityManagementScreen()),
              ),
              icon: Icon(Icons.menu, color: textColor),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainTemperature(WeatherModel weather) {
    final textColor = AppTheme.getTextColor(weather);

    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [textColor, textColor.withOpacity(0.7)],
          ).createShader(bounds),
          child: Text(
            '${weather.temperature.toInt()}°',
            style: TextStyle(
              fontSize: 100,
              fontWeight: FontWeight.w300,
              color: textColor,
            ),
          ),
        ),
        Text(
          weather.weatherDescription,
          style: TextStyle(fontSize: 22, color: textColor, letterSpacing: 1.2),
        ),
        const SizedBox(height: 6),
        Text(
          "Feels like ${weather.feelsLike.toInt()}°",
          style: TextStyle(color: textColor.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildSunCard(WeatherModel weather) {
    return _glassContainer(
      weather: weather,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _sunItem(
            "Sunrise",
            DateFormat('hh:mm a').format(weather.sunrise),
            Icons.wb_sunny,
            weather,
          ),
          _sunItem(
            "Sunset",
            DateFormat('hh:mm a').format(weather.sunset),
            Icons.nights_stay,
            weather,
          ),
        ],
      ),
    );
  }

  Widget _sunItem(
    String title,
    String value,
    IconData icon,
    WeatherModel weather,
  ) {
    final textColor = AppTheme.getTextColor(weather);

    return Column(
      children: [
        Icon(icon, color: textColor.withOpacity(0.7), size: 20),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildLifeIndexGrid(WeatherModel weather) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _infoCard(
          "Humidity",
          "${weather.humidity}%",
          Icons.water_drop,
          weather,
        ),
        _infoCard("Wind", "${weather.windSpeed} km/h", Icons.air, weather),
        _infoCard("Pressure", "${weather.pressure} hPa", Icons.speed, weather),
        _infoCard("Clouds", "${weather.cloudiness}%", Icons.cloud, weather),
      ],
    );
  }

  Widget _buildAdvancedDetails(WeatherModel weather) {
    final textColor = AppTheme.getTextColor(weather);

    return _glassContainer(
      weather: weather,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Details",
            style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 16),
          ),
          const SizedBox(height: 10),
          _row(
            Icons.visibility,
            "Visibility",
            "${weather.visibility / 1000} km",
            weather,
          ),
          _row(Icons.grain, "Rain (1h)", "${weather.rainVolume1h} mm", weather),
          _row(
            Icons.ac_unit,
            "Snow (1h)",
            "${weather.snowVolume1h} mm",
            weather,
          ),
          _row(
            Icons.thermostat,
            "Min Temp",
            "${weather.minTemperature.toInt()}°",
            weather,
          ),
          _row(
            Icons.whatshot,
            "Max Temp",
            "${weather.maxTemperature.toInt()}°",
            weather,
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String t, String v, WeatherModel weather) {
    final textColor = AppTheme.getTextColor(weather);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: textColor.withOpacity(0.7), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(t, style: TextStyle(color: textColor.withOpacity(0.6))),
          ),
          Text(v, style: TextStyle(color: textColor)),
        ],
      ),
    );
  }

  Widget _infoCard(
    String title,
    String value,
    IconData icon,
    WeatherModel weather,
  ) {
    final textColor = AppTheme.getTextColor(weather);

    return _glassContainer(
      weather: weather,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(icon, color: textColor.withOpacity(0.7)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassContainer({
    required Widget child,
    EdgeInsets? padding,
    double? width,
    WeatherModel? weather,
  }) {
    final Color glassColor = AppTheme.getGlassColor(weather);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: width,
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: glassColor.withOpacity(0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassColor.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: glassColor.withOpacity(0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: glassColor.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  String _getBackgroundImage(WeatherModel? weather) {
    if (weather == null) return 'assets/images/sunny.jpg';

    final condition = weather.weatherCondition.toLowerCase();

    if (!weather.isDayTime) return 'assets/images/night.jpg';
    if (condition.contains('rain')) return 'assets/images/rain.jpg';
    if (condition.contains('cloud')) return 'assets/images/cloudy.jpg';
    if (condition.contains('snow')) return 'assets/images/snow.jpg';

    return 'assets/images/sunny.jpg';
  }
}
