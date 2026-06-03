class AppConstants {
  // API Configuration
  static const String baseUrl = 'https://api.chalochaly.com';
  static const int connectionTimeout = 30000; // milliseconds
  static const int receiveTimeout = 30000; // milliseconds
  
  // Database
  static const String databaseName = 'chalo_chaly.db';
  static const int databaseVersion = 7; // Fixed missing columns in users table
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const String mobileNumberPattern = r'^(\+92|0)?[0-9]{10}$';
  
  // Pagination
  static const int pageSize = 20;
  
  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 1);
  
  // Animation Duration
  static const Duration shortAnimationDuration = Duration(milliseconds: 300);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 500);
  static const Duration longAnimationDuration = Duration(milliseconds: 800);
  
  // Shared Preferences Keys
  static const String spUserToken = 'user_token';
  static const String spUserId = 'user_id';
  static const String spUserType = 'user_type';
  static const String spUserName = 'user_name';
  static const String spUserMobile = 'user_mobile';
  static const String spIsLoggedIn = 'is_logged_in';
  static const String spRememberMe = 'remember_me';
  
  // User Types
  static const String userTypeDriver = 'driver';
  static const String userTypePassenger = 'passenger';
}
