class AppConstants {
  AppConstants._();
  static const String appName = 'Diva Drivers';

  /// Shown on the splash footer.
  static const String appVersion = '1.0.0';
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String accept = 'Accept';
  static const String serverFailure = 'Server Failure';
  static const String cacheFailure = 'Cache Failure';
  static const String unexpectedError = 'Unexpected Error';
  static const String authorization = 'Authorization';
  static const String arabic = 'ar';
  static const String english = 'en';
  static const String sa = 'SA';

  // Local storage keys
  static const String themeModeKey = 'theme_mode';
  static const String localeKey = 'locale';
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'auth_user_id';

  /// `result.error` codes meaning the bearer token is missing or no longer
  /// valid: the session is cleared and the courier goes back to login.
  static const Set<String> sessionErrorCodes = {
    'token_missing',
    'token_invalid',
  };

  /// "تعذّر التسليم" reason ids that mean the customer refused the order
  /// (sent to `/orders/refused`; the others go to `/orders/no-answer`).
  /// NOTE: stand-in until `/orders/reasons` says which route each reason
  /// belongs to.
  static const Set<int> refusedReasonIds = {4};

  /// Odoo language codes for the app's languages (`lang` in the API).
  static const String apiLangArabic = 'ar_001';
  static const String apiLangEnglish = 'en_US';

  /// Support channels (`showAppSupportSheet`) and the privacy policy page.
  static const String supportPhone = '920031366';
  static const String supportEmail = 'info@diva.sa';
  static const String privacyPolicyUrl = 'https://diva.sa/privacy-policy/';

  /// Push notifications
  static const String channelId = 'app_channel';
  static const String channelName = 'Notifications';
  static const String channelDescription = 'App notifications';
  static const String defaultTitle = 'New Notification';
  static const String defaultBody = 'You have a notification';
  static const String androidIcon = '@mipmap/ic_launcher';
  static const String androidSound = 'notification_sound';
  static const String iosSound = 'notification_sound.aiff';
}
