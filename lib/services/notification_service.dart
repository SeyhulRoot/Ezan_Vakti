import '../models/types.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> init() async {
    print("NotificationService: init (MOCKED)");
  }

  Future<void> schedulePrayerTimes(
      PrayerData prayerData, AppSettings settings) async {
      print("NotificationService: schedulePrayerTimes (MOCKED)");
  }

  Future<void> cancelAll() async {
     print("NotificationService: cancelAll (MOCKED)");
  }
}
