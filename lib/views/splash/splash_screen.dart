import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:live_weather_app/controllers/splash_provider.dart';
import 'package:live_weather_app/views/search/search_screen.dart';
import 'package:live_weather_app/views/weather/weather_screen.dart';
import 'package:live_weather_app/components/glass_card.dart';
import 'package:provider/provider.dart';
import '../../controllers/weather_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/weather_model.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
@override
void initState() {
  super.initState();

  _initializeApp();
}

Future<void> _initializeApp() async {
  final provider =
    Provider.of<SplashProvider>(context, listen: false);

  // ✅ WAIT for shared preference data
  await provider.loadLastLocationWeather();

  // ✅ THEN decide navigation
  await _checkLocationPermissionAndNavigate();
}

Future<void> _checkLocationPermissionAndNavigate() async {

  final provider =
    Provider.of<SplashProvider>(context, listen: false);

  bool granted = await provider.requestLocationPermission();

  if (!mounted) return;

  // ✅ ALWAYS go to WeatherScreen if we have data
if (provider.currentWeather != null) {
  // 🔥 IMPORTANT: move data to WeatherProvider
  final weatherProvider =
      Provider.of<WeatherProvider>(context, listen: false);

  weatherProvider.setCurrentWeather(provider.currentWeather!);

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const WeatherScreen()),
  );

  // 🔥 silent update
  if (granted) {
    provider.updateWeatherSilently();
  }

  return;
}

  // ❌ No saved data
if (granted) {
  final weatherProvider =
      Provider.of<WeatherProvider>(context, listen: false);

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const WeatherScreen()),
  );

  // 🔥 CRITICAL: fetch weather after navigation
  Future.microtask(() {
    provider.updateWeatherSilently().then((_) {
      if (provider.currentWeather != null) {
        weatherProvider.setCurrentWeather(provider.currentWeather!);
      }
    });
  });
} else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<SplashProvider>(context);
    final weather = weatherProvider.currentWeather; // <-- cast to correct type

    // Get adaptive background image
    String backgroundImage = 'assets/images/sunny.jpg';
    if (weather != null) {
      final condition = weather.weatherCondition.toLowerCase();
      if (!weather.isDayTime) {
        backgroundImage = 'assets/images/night.jpg';
      } else if (condition.contains('rain')) {
        backgroundImage = 'assets/images/rain.jpg';
      } else if (condition.contains('cloud')) {
        backgroundImage = 'assets/images/cloudy.jpg';
      } else if (condition.contains('snow')) {
        backgroundImage = 'assets/images/snow.jpg';
      }
    }

    return DefaultTextStyle(
  style: TextStyle(fontFamily: 'Poppins'),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Image.asset(
              backgroundImage,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
            Container(
              color: Colors.black.withOpacity(0.1),
            ),
            Center(
              child: GlassCard(
                weather: weather, // <-- pass WeatherModel? safely
                width: 150,
                height: 150,
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.getTextColor(weather),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
