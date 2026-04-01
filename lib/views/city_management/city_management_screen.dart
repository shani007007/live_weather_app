import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:live_weather_app/controllers/city_management_provider.dart';
import 'package:provider/provider.dart';

import '../../controllers/weather_provider.dart';
import '../../models/weather_model.dart';
import '../../core/theme/app_theme.dart';
import '../../controllers/weather_provider.dart';
import '../search/search_screen.dart'; // <-- apni search screen path set karo

class CityManagementScreen extends StatefulWidget {
  const CityManagementScreen({super.key});

  @override
  State<CityManagementScreen> createState() => _CityManagementScreenState();
}

class _CityManagementScreenState extends State<CityManagementScreen> {
  bool _isNavigating = false;

@override
void initState() {
  super.initState();

  final provider = Provider.of<CityManagementProvider>(context, listen: false);

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    // ✅ FIRST LOAD FROM SHARED PREFS
    await provider.loadSavedCities();

    // ✅ THEN FETCH WEATHER
    await provider.fetchWeatherForSavedCities();
  });
}

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CityManagementProvider>(context);

    return DefaultTextStyle(
      style: TextStyle(fontFamily: 'Poppins'),
      child: Scaffold(
        extendBodyBehindAppBar: true,

        /// ✅ APP BAR FIXED (+ BUTTON ADDED)
        appBar: AppBar(
          title: const Text("City Management"),

          /// ✅ DYNAMIC COLOR BASED ON WEATHER
          backgroundColor: _getAppBarColor(provider.currentWeather),

          elevation: 0,

          /// ✅ AUTO ICON COLOR (ALWAYS VISIBLE)
          iconTheme: IconThemeData(
            color: _getAppBarContentColor(provider.currentWeather),
          ),

          actions: [
            IconButton(
              icon: Icon(
                Icons.add,
                color: _getAppBarContentColor(provider.currentWeather),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
              },
            ),
          ],

          /// ✅ TEXT COLOR FIX
          titleTextStyle: TextStyle(
            color: _getAppBarContentColor(provider.currentWeather),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),

          centerTitle: false,
        ),

        body: Stack(
          children: [
            /// SCREEN BACKGROUND
            Positioned.fill(
              child: Image.asset(
                _getBackgroundImage(provider.currentWeather),
                fit: BoxFit.cover,
              ),
            ),

            SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.savedCities.length,
                itemBuilder: (context, index) {
                  final city = provider.savedCities[index];
                  final weather = provider.citiesWeather[city];

                  if (weather == null) {
                    return const SizedBox(
                      height: 120,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return Dismissible(
                    key: Key(city),
                    direction: DismissDirection.endToStart,

                    onDismissed: (_) {
                      provider.removeCity(city);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("$city removed"),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },

                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _cityCard(
                        weather,
                        provider,
                        provider.savedCities.length > 1, // 👈 LOGIC HERE
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PROFESSIONAL CARD =================

  Widget _cityCard(
    WeatherModel weather,
    CityManagementProvider  provider,
    bool canDelete,
  ) {
    return GestureDetector(
      onTap: () async {
        if (_isNavigating) return; // ✅ prevent multiple taps

        _isNavigating = true;

        // ✅ instant UI response
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Loading weather..."),
            duration: Duration(milliseconds: 800),
          ),
        );

        // ✅ use cached weather instead of API
        provider.setCurrentWeatherDirect(weather);

// 🔥 ADD THIS EXACTLY BELOW
Provider.of<WeatherProvider>(context, listen: false)
    .setCurrentWeather(weather);

        if (!mounted) return;
        Navigator.pop(context);

        _isNavigating = false;
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            /// IMAGE
            Positioned.fill(
              child: Image.asset(
                _getBackgroundImage(weather),
                fit: BoxFit.cover,
              ),
            ),

            /// GRADIENT
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.15),
                      Colors.black.withOpacity(0.4),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            /// GLASS
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    color: Colors.white.withOpacity(0.05),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                ),
              ),
            ),

            /// CONTENT
            Container(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weather.cityName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        weather.weatherDescription,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${weather.minTemperature.toInt()}° / ${weather.maxTemperature.toInt()}°",
                        style: const TextStyle(color: Colors.white60),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "${weather.temperature.toInt()}°",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Image.network(
                          "https://openweathermap.org/img/wn/${weather.weatherIcon}@2x.png",
                          width: 50,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // /// ✅ DELETE BUTTON (NOW ON TOP 🔥)
            // if (canDelete)
            //   Positioned(
            //     top: 8,
            //     right: 8,
            //     child: GestureDetector(
            //       onTap: () {
            //         provider.removeCity(weather.cityName);
            //       },
            //       child: Container(
            //         padding: const EdgeInsets.all(6),
            //         decoration: BoxDecoration(
            //           color: Colors.black.withOpacity(0.5),
            //           shape: BoxShape.circle,
            //         ),
            //         child: const Icon(
            //           Icons.delete_outline,
            //           color: Colors.transparent,
            //           size: 18,
            //         ),
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }

  // ================= APPBAR COLOR =================

  Color _getAppBarColor(WeatherModel? weather) {
    if (weather == null) {
      return Colors.black.withOpacity(0.3);
    }

    final condition = weather.weatherCondition.toLowerCase();

    /// Dark overlay for bright backgrounds
    if (condition.contains('clear') || condition.contains('sun')) {
      return Colors.black.withOpacity(0.25);
    }

    /// Medium overlay for cloudy
    if (condition.contains('cloud')) {
      return Colors.black.withOpacity(0.35);
    }

    /// Strong overlay for rain/snow
    if (condition.contains('rain') || condition.contains('snow')) {
      return Colors.black.withOpacity(0.45);
    }

    /// Night already dark → lighter overlay
    if (!weather.isDayTime) {
      return Colors.black.withOpacity(0.2);
    }

    return Colors.black.withOpacity(0.3);
  }

  // ================= APPBAR TEXT COLOR =================

  Color _getAppBarContentColor(WeatherModel? weather) {
    if (weather == null) return Colors.white;

    /// Always white works best on dynamic backgrounds
    return Colors.white;
  }
  // ================= BACKGROUND =================

  String _getBackgroundImage(WeatherModel? weather) {
    if (weather == null) return 'assets/images/sunny.jpg';

    final condition = weather.weatherCondition.toLowerCase();

    if (!weather.isDayTime) {
      return 'assets/images/night.jpg';
    }

    if (condition.contains('rain')) {
      return 'assets/images/rain.jpg';
    }

    if (condition.contains('cloud')) {
      return 'assets/images/cloudy.jpg';
    }

    if (condition.contains('snow')) {
      return 'assets/images/snow.jpg';
    }

    return 'assets/images/sunny.jpg';
  }
}
