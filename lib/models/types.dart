class PrayerData {
  final Map<String, String> timings;
  final DateInfo date;

  PrayerData({required this.timings, required this.date});

  factory PrayerData.fromJson(Map<String, dynamic> json) {
    return PrayerData(
      timings: Map<String, String>.from(json['timings']),
      date: DateInfo.fromJson(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timings': timings,
      'date': date.toJson(),
    };
  }
}

class DateInfo {
  final String readable;
  final String timestamp;

  DateInfo({required this.readable, required this.timestamp});

  factory DateInfo.fromJson(Map<String, dynamic> json) {
    return DateInfo(
      readable: json['readable'],
      timestamp: json['timestamp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'readable': readable,
      'timestamp': timestamp,
    };
  }
}

class AppSettings {
  final String city;
  final String country;
  final bool notificationsEnabled;
  final int notificationAdvanceMinutes;
  final String theme; // 'light' or 'dark'
  final String notificationSound;

  AppSettings({
    required this.city,
    required this.country,
    required this.notificationsEnabled,
    required this.notificationAdvanceMinutes,
    required this.theme,
    required this.notificationSound,
  });

  factory AppSettings.defaults() {
    return AppSettings(
      city: 'Istanbul',
      country: 'Turkey',
      notificationsEnabled: true,
      notificationAdvanceMinutes: 15,
      theme: 'light',
      notificationSound: 'chime',
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      city: json['city'] ?? 'Istanbul',
      country: json['country'] ?? 'Turkey',
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      notificationAdvanceMinutes: json['notificationAdvanceMinutes'] ?? 15,
      theme: json['theme'] ?? 'light',
      notificationSound: json['notificationSound'] ?? 'chime',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'country': country,
      'notificationsEnabled': notificationsEnabled,
      'notificationAdvanceMinutes': notificationAdvanceMinutes,
      'theme': theme,
      'notificationSound': notificationSound,
    };
  }

  AppSettings copyWith({
    String? city,
    String? country,
    bool? notificationsEnabled,
    int? notificationAdvanceMinutes,
    String? theme,
    String? notificationSound,
  }) {
    return AppSettings(
      city: city ?? this.city,
      country: country ?? this.country,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationAdvanceMinutes: notificationAdvanceMinutes ?? this.notificationAdvanceMinutes,
      theme: theme ?? this.theme,
      notificationSound: notificationSound ?? this.notificationSound,
    );
  }
}

class DailyContent {
  final ContentItem ayet;
  final ContentItem hadis;

  DailyContent({required this.ayet, required this.hadis});

  factory DailyContent.fromJson(Map<String, dynamic> json) {
    return DailyContent(
      ayet: ContentItem.fromJson(json['ayet']),
      hadis: ContentItem.fromJson(json['hadis']),
    );
  }
}

class ContentItem {
  final String text;
  final String source;

  ContentItem({required this.text, required this.source});

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      text: json['text'],
      source: json['source'],
    );
  }
}

class QuizQuestion {
  final int id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
    );
  }
}
