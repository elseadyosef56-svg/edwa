class HiveConstants {
  static const String settingsBox = 'settings';
  static const String tasbihBox = 'tasbih';
  static const String khatmaBox = 'khatma';
  static const String bookmarksBox = 'bookmarks';
  static const String lastReadBox = 'last_read';

  // Settings keys
  static const String isDarkMode = 'is_dark_mode';
  static const String language = 'language';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String adhanSound = 'adhan_sound';
  static const String preAdhanAlert = 'pre_adhan_alert';
  static const String downloadAudio = 'download_audio';
  static const String calculationMethod = 'calculation_method';
  static const String madhab = 'madhab';

  // Tasbih keys
  static const String tasbihCount = 'tasbih_count';
  static const String tasbihTarget = 'tasbih_target';
  static const String tasbihZikr = 'tasbih_zikr';
  static const String tasbihHistory = 'tasbih_history';

  // Khatma keys
  static const String khatmaCurrentPage = 'khatma_current_page';
  static const String khatmaTarget = 'khatma_target';
  static const String khatmaStartDate = 'khatma_start_date';
  static const String khatmaPagesRead = 'khatma_pages_read';

  // Last Read keys
  static const String lastReadSurah = 'last_read_surah';
  static const String lastReadAyah = 'last_read_ayah';
  static const String lastReadPage = 'last_read_page';
}

class AppConstants {
  static const String appName = 'مسلم ليبيا';
  static const String appNameEn = 'Muslim Libya';
  static const String version = '1.0.0';
  static const String developer = 'يوسف السيد';
  static const String developerEn = 'Yusuf Al-Sayed';
  static const String developerDescription = '''
هذا التطبيق تم تصميمه بواسطة يوسف السيد
مبرمج ومطور مواقع وتطبيقات
متخصص في الأمن السيبراني والذكاء الاصطناعي
جميع الحقوق محفوظة ليوسف السيد
''';
  static const String developerDescriptionEn = '''
This application was designed by Yusuf Al-Sayed
Programmer, Web & App Developer,
Cybersecurity and Artificial Intelligence Specialist.
All rights reserved to Yusuf Al-Sayed.
''';

  // Audio URLs
  static const String alafasyBaseUrl =
      'https://server8.mp3quran.net/afs/';
  static const String adhanAlafasyUrl =
      'https://server8.mp3quran.net/afs/adhan.mp3';

  // Prayer calculation
  static const double libyaTripoli_lat = 32.9023;
  static const double libyaTripoli_lng = 13.1806;

  // Quran
  static const int totalPages = 604;
  static const int totalSurahs = 114;
  static const int totalJuz = 30;
  static const int totalAyahs = 6236;
}
