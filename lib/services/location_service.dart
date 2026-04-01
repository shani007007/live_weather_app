import 'package:geolocator/geolocator.dart';

class LocationService {

  /// ✅ Request Permission PROPERLY
  Future<bool> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return false; // ❌ Location OFF
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      return false; // ❌ permanently denied
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// ✅ Get Current Location
  Future<Position?> getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }
}