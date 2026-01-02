import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LocationService {
  Future<String?> getCurrentCity() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return null;
    } 

    try {
      final position = await Geolocator.getCurrentPosition();
      
      // Reverse Geocoding via a free API (e.g. OpenStreetMap Nominatim) or Google Maps
      // Using Nominatim for simplicity (requires User-Agent)
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}');
      final response = await http.get(url, headers: {'User-Agent': 'EzanVaktiApp/1.0'});
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['address'];
        // Try city, then town, then state
        return address['city'] ?? address['town'] ?? address['state'] ?? address['province'];
      }
    } catch (e) {
      print("Location Reverse Geocode Error: $e");
    }
    return null;
  }
}
