import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:live_weather_app/core/theme/app_theme.dart';
import 'package:live_weather_app/models/weather_model.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final WeatherModel? weather; // pass current weather to adjust theme

  const GlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.weather,
  });

  @override
  Widget build(BuildContext context) {
    // Get the adaptive glass color from theme
    final Color glassColor = AppTheme.getGlassColor(weather);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: glassColor, // adaptive color
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: glassColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: child,
        ),
      ),
    );
  }
}
