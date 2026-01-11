import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/types.dart';
import 'services/prayer_service.dart';
import 'services/gemini_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';

// --- Services ---
final prayerServiceProvider = Provider((ref) => PrayerService());
// TODO: Replace with actual key or environment variable
final geminiServiceProvider = Provider((ref) => GeminiService(dotenv.env['GEMINI_API_KEY'] ?? '')); 

final locationServiceProvider = Provider((ref) => LocationService());
final notificationServiceProvider = Provider((ref) => NotificationService());

// --- Settings State ---
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings.defaults()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('app_settings');
    if (jsonString != null) {
      state = AppSettings.fromJson(jsonDecode(jsonString));
    }
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    state = newSettings;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('app_settings', jsonEncode(newSettings.toJson()));
  }

  Future<void> updateCity(String city, String country) async {
    final newSettings = state.copyWith(city: city, country: country);
    updateSettings(newSettings);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

// --- Data Providers ---
final prayerTimesProvider = FutureProvider<PrayerData?>((ref) async {
  final settings = ref.watch(settingsProvider);
  final service = ref.read(prayerServiceProvider);
  return service.getPrayerTimes(settings.city, settings.country);
});

final dailyContentProvider = FutureProvider<DailyContent>((ref) async {
  final service = ref.read(geminiServiceProvider);
  return service.fetchDailyContent();
});

// Auto-detect location on load
final locationInitializerProvider = FutureProvider<void>((ref) async {
  final service = ref.read(locationServiceProvider);
  final city = await service.getCurrentCity();
  if (city != null) {
    final settingsNotifier = ref.read(settingsProvider.notifier);
    // Simple check: if city is different, update.
    // Ideally check against current state, but accessing notifier is safe.
    // We assume default is 'Istanbul', if detected is different, update.
    // Or just update always to match location.
    // For now, let's just log or implement if user enabled 'auto-location', 
    // but the app default behavior was auto-detect.
    // Let's check current value from the notifier's state? 
    // Not easily accessible inside a FutureProvider without watching, 
    // but we can just fire and forget or use a Side Effect.
    // Better: let the UI trigger this or use a specialized notifier.
    // For simplicity, we'll leave it as a callable function from main/home.
  }
});
