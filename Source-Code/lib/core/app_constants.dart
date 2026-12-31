/// Shared constants for Picora — Cultural & Heritage.
abstract final class AppConstants {
  static const String appName = 'Picora';
  static const String appFullName = 'Picora — Cultural & Heritage';
  static const String appVersion = '1.0.0';

  static const List<String> categories = [
    'All',
    'Monuments',
    'Temples',
    'Textiles',
    'Art Forms',
    'Architecture',
    'Traditions',
  ];

  static const List<String> regions = [
    'All Regions',
    'North India',
    'South India',
    'East India',
    'West India',
    'Central India',
  ];

  static const List<String> pinTypes = [
    'All Pins',
    'Temple',
    'Monument',
    'Cultural Centre',
  ];

  static const int maxLoginAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 2);
  static const Duration storageTimeout = Duration(seconds: 4);

  // SharedPreferences keys
  static const String keySavedPhotos = 'picora_saved_photos_v1';
  static const String keySavedDiscoveries = 'picora_saved_discoveries_v1';
  static const String keyNotes = 'picora_notes_v1';
  static const String keyQuizHistory = 'picora_quiz_history_v1';
  static const String keyCompletedLessons = 'picora_completed_lessons_v1';
  static const String keyLanguage = 'picora_language_v1';
  static const String keyTheme = 'picora_theme_v1';
  static const String keyNotifications = 'picora_notifications_v1';
  static const String keyUsers = 'picora_users_v1';
  static const String keyActiveEmail = 'picora_active_email_v1';
  static const String keyFailedAttempts = 'picora_failed_attempts_v1';
  static const String keyLockoutUntil = 'picora_lockout_until_v1';
}
