class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Reservy';
  static const String appVersion = '2.0.0';
  static const String appTagline = 'Premium Hotel Booking Experience';

  // Animation Durations
  static const Duration quickAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // Padding & Spacing
  static const double paddingXS = 4.0;
  static const double paddingSM = 8.0;
  static const double paddingMD = 16.0;
  static const double paddingLG = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  // Border Radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusRound = 100.0;

  // Card Elevation
  static const double elevationSM = 2.0;
  static const double elevationMD = 4.0;
  static const double elevationLG = 8.0;

  // Image Placeholders
  static const String hotelPlaceholder =
      'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800';
  static const String userPlaceholder =
      'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200';

  // Storage Keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyThemeMode = 'theme_mode';
  static const String keyFavorites = 'favorites';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxReviewLength = 500;
}
