import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:live_weather_app/controllers/city_management_provider.dart';
import 'package:live_weather_app/controllers/search_provider.dart';
import 'package:live_weather_app/views/weather/weather_screen.dart';
import 'package:provider/provider.dart';

import '../../controllers/weather_provider.dart';
import '../../models/weather_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isSelectingCity = false;
  bool _isLoadingLocation = false; // ✅ NEW

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<SearchProvider>();
    final weatherProvider = context
        .read<WeatherProvider>(); // for passing data forward
    final cityProvider = context
        .read<CityManagementProvider>(); // for saving city
    final WeatherModel? weather = searchProvider.currentWeather;

    // Colors & overlay
    final overlayColor = Colors.black.withOpacity(0.25);
    final textColor = Colors.white;
    final hintColor = Colors.white70;

    return DefaultTextStyle(
      style: TextStyle(fontFamily: 'Poppins'),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Search City'),
          backgroundColor: _getAppBarColor(weather),
          elevation: 0,
          iconTheme: IconThemeData(color: _getAppBarContentColor(weather)),
          centerTitle: true,
          systemOverlayStyle: weather != null && weather.isDayTime
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.light,
        ),
        body: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                _getBackgroundImage(weather),
                fit: BoxFit.cover,
              ),
            ),
            // Dark overlay
            Positioned.fill(child: Container(color: overlayColor)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Glassy Search Field
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: TextField(
                            controller: _controller,
                            style: TextStyle(color: textColor),
                            cursorColor: textColor,
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.search, color: textColor),
                              hintText: 'Enter city name',
                              hintStyle: TextStyle(color: hintColor),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                            ),
                            onChanged: (query) {
                              if (query.trim().isEmpty) {
                                searchProvider.clearSearchSuggestions();
                              } else {
                                searchProvider.fetchCitySuggestions(
                                  query.trim(),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    if (_isSelectingCity)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: CircularProgressIndicator(color: Colors.white),
                      ),

                    // Loading Indicator
                    if (searchProvider.isLoadingSuggestions)
                      LinearProgressIndicator(
                        color: Colors.white.withOpacity(0.8),
                        backgroundColor: Colors.white.withOpacity(0.1),
                      ),

                    // Error Message
                    if (searchProvider.suggestionError != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          searchProvider.suggestionError!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),

                    // Suggestions List
                    Expanded(
                      child:
                          searchProvider.searchSuggestions.isEmpty &&
                              !searchProvider.isLoadingSuggestions
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Please enter a city name to search\n OR \n',
                                    style: TextStyle(color: textColor),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),

                                  // 🔥 ENABLE LOCATION (SETTINGS)
                                  GestureDetector(
                                    onTap: () async {
                                      await Geolocator.openLocationSettings();
                                    },
                                    child: Text(
                                      'Enable Live Location',
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        decoration: TextDecoration.underline,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // 🔥 NEW: USE CURRENT LOCATION BUTTON
                                  ElevatedButton.icon(
                                    onPressed:
                                        (_isLoadingLocation ||
                                            searchProvider.isLoading)
                                        ? null // 🔥 disables button
                                        : () async {
                                            setState(() {
                                              _isLoadingLocation = true;
                                            });

                                            final granted = await searchProvider
                                                .requestLocationPermission();

                                            if (!granted) {
                                              setState(() {
                                                _isLoadingLocation = false;
                                              });

                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Enable location permission first',
                                                  ),
                                                ),
                                              );
                                              return;
                                            }

                                            await searchProvider
                                                .fetchWeatherByLocation();

                                            if (!mounted) return;

                                            setState(() {
                                              _isLoadingLocation = false;
                                            });

                                            if (searchProvider.errorMessage ==
                                                null) {
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const WeatherScreen(),
                                                ),
                                              );
                                            }
                                          },
                                    icon: _isLoadingLocation
                                        ? const SizedBox(
                                            height: 16,
                                            width: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.my_location),
                                    label: Text(
                                      _isLoadingLocation
                                          ? 'Loading...'
                                          : 'Use Current Location',
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              separatorBuilder: (_, __) => Divider(
                                color: Colors.white.withOpacity(0.2),
                                height: 1,
                              ),
                              itemCount:
                                  searchProvider.searchSuggestions.length + 1,
                              itemBuilder: (context, index) {
                                // Current Location
                                if (index == 0) {
                                  return _glassTile(
                                    child: ListTile(
                                      leading: Icon(
                                        Icons.my_location,
                                        color: textColor,
                                      ),
                                      title: Row(
                                        children: [
                                          Text(
                                            'Use Current Location',
                                            style: TextStyle(color: textColor),
                                          ),
                                          const SizedBox(width: 10),

                                          if (_isLoadingLocation)
                                            const SizedBox(
                                              height: 16,
                                              width: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            ),
                                        ],
                                      ),
                                      enabled: !searchProvider.isLoading,
                                      onTap: () async {
                                        if (_isLoadingLocation ||
                                            searchProvider.isLoading)
                                          return;

                                        setState(() {
                                          _isLoadingLocation =
                                              true; // ✅ start loading
                                        });

                                        final granted = await searchProvider
                                            .requestLocationPermission();

                                        if (!granted) {
                                          setState(() {
                                            _isLoadingLocation = false;
                                          });

                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Enable location for better accuracy',
                                              ),
                                            ),
                                          );
                                          return;
                                        }

                                        await searchProvider
                                            .fetchWeatherByLocation();

                                        if (!mounted) return;

                                        setState(() {
                                          _isLoadingLocation =
                                              false; // ✅ stop loading
                                        });

                                        if (searchProvider.errorMessage ==
                                            null) {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const WeatherScreen(),
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                searchProvider.errorMessage!,
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  );
                                }

                                // City Tile
                                final city =
                                    searchProvider.searchSuggestions[index - 1];

                                return _glassTile(
                                  child: ListTile(
                                    leading: Icon(
                                      Icons.location_city,
                                      color: textColor,
                                    ),
                                    title: Text(
                                      city,
                                      style: TextStyle(color: textColor),
                                    ),
                                    enabled:
                                        !_isSelectingCity &&
                                        !searchProvider.isLoading,

                                    onTap: () async {
                                      if (_isSelectingCity ||
                                          searchProvider.isLoading)
                                        return;

                                      setState(() {
                                        _isSelectingCity = true;
                                      });

                                      await searchProvider.fetchWeatherByCity(
                                        city,
                                      );

                                      if (!mounted) return;

                                      if (searchProvider.errorMessage == null) {
                                        // 🔥 SYNC WITH OTHER PROVIDERS
                                        weatherProvider.setCurrentWeather(
                                          searchProvider.currentWeather!,
                                        );
                                        cityProvider.addCity(city);
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const WeatherScreen(),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              searchProvider.errorMessage!,
                                            ),
                                          ),
                                        );
                                      }

                                      setState(() {
                                        _isSelectingCity = false;
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Glass tile wrapper
  Widget _glassTile({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  // ================= APPBAR COLOR =================
  Color _getAppBarColor(WeatherModel? weather) {
    if (weather == null) return Colors.black.withOpacity(0.25);
    final condition = weather.weatherCondition.toLowerCase();
    if (condition.contains('clear') || condition.contains('sun')) {
      return Colors.black.withOpacity(0.25);
    }
    if (condition.contains('cloud')) {
      return Colors.black.withOpacity(0.35);
    }
    if (condition.contains('rain') || condition.contains('snow')) {
      return Colors.black.withOpacity(0.45);
    }
    if (!weather.isDayTime) return Colors.black.withOpacity(0.2);
    return Colors.black.withOpacity(0.25);
  }

  Color _getAppBarContentColor(WeatherModel? weather) => Colors.white;

  // ================= BACKGROUND =================
  String _getBackgroundImage(WeatherModel? weather) {
    if (weather == null) return 'assets/images/sunny.jpg';
    final condition = weather.weatherCondition.toLowerCase();
    if (!weather.isDayTime) return 'assets/images/night.jpg';
    if (condition.contains('rain')) return 'assets/images/rain.jpg';
    if (condition.contains('cloud')) return 'assets/images/cloudy.jpg';
    if (condition.contains('snow')) return 'assets/images/snow.jpg';
    return 'assets/images/sunny.jpg';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkLocationOnReturn();
  }

  Future<void> _checkLocationOnReturn() async {
    final provider = Provider.of<SearchProvider>(context, listen: false);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (serviceEnabled && provider.currentWeather == null) {
      await provider.fetchWeatherByLocation();

      if (!mounted) return;

      if (provider.errorMessage == null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WeatherScreen()),
        );
      }
    }
  }
}
