import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/types.dart';

class PrayerService {
  static const String _cacheKeyPrefix = 'prayer_times_cache_';

  Future<PrayerData?> getPrayerTimes(String city, String country) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final cacheKey = '${_cacheKeyPrefix}${city}_$today';

    final prefs = await SharedPreferences.getInstance();

    // Check Cache
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        return PrayerData.fromJson(jsonDecode(cached));
      } catch (e) {
        print("Cache parse error: $e");
      }
    }

    // Fetch API
    try {
      // Method 13: Diyanet
      final url = Uri.parse('https://api.aladhan.com/v1/timingsByCity?city=$city&country=$country&method=13');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['code'] == 200 && data['data'] != null) {
          final prayerData = PrayerData.fromJson(data['data']);
          
          // Save to cache
          prefs.setString(cacheKey, jsonEncode(prayerData.toJson()));
          return prayerData;
        }
      }
    } catch (e) {
      print("Prayer API Error: $e");
    }
    return null;
  }
}
