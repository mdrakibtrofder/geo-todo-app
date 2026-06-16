/// App-wide configuration constants.
class AppConfig {
  AppConfig._();

  static const String appName = 'Geo Todo';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Geo-tagged todo and activity tracking with AI image generation';

  static const String activitiesBoxName = 'activities_box';
  static const String settingsBoxName = 'settings_box';

  static const String geminiApiKeyKey = 'gemini_api_key';
  static const String themeModeKey = 'theme_mode';
  static const String defaultMapStyleKey = 'default_map_style';

  static String get version => appVersion;

  static const String geminiBase = 'https://generativelanguage.googleapis.com';
  static String get geminiImageEndpoint =>
      '$geminiBase/v1beta/models/imagen-3.0-generate-002:predict';
  static String get geminiTextEndpoint =>
      '$geminiBase/v1beta/models/gemini-2.0-flash:generateContent';
}
