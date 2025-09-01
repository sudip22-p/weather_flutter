import 'package:geolocator/geolocator.dart';

Future<Map<String, dynamic>> getUserLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    // Location services are not enabled
    return {"error": "Location services are not enabled"};
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return {"error": "Location permissions are denied"};
    }
  }

  if (permission == LocationPermission.deniedForever) {
    // Permissions are denied forever
    return {"error": "Location permissions are denied forever"};
  }

  Position position = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
  final locationData = {
    "latitude": position.latitude,
    "longitude": position.longitude,
  };
  return locationData;
}
