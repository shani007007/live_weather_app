import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:live_weather_app/controllers/city_management_provider.dart';
import 'package:live_weather_app/controllers/search_provider.dart';
import 'package:live_weather_app/controllers/splash_provider.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'controllers/weather_provider.dart';
import 'views/splash/splash_screen.dart';
import 'views/search/search_screen.dart';
import 'views/weather/weather_screen.dart';
import 'views/city_management/city_management_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.white.withOpacity(0.25),
    systemNavigationBarDividerColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
    ChangeNotifierProvider(create: (_) => SplashProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => CityManagementProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
      ],
      child: MaterialApp(
        home: const SplashScreen(),
  theme: AppTheme.lightTheme,
  debugShowCheckedModeBanner: false,
  builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: child ?? const SizedBox(),
  ),
      ),
    );
  }
}

