class AppConstants {
  // App Info
  static const String appName = 'GramSahayak';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  static const String awsApiGatewayUrl = 'YOUR_AWS_API_GATEWAY_URL';
  
  // Storage Keys
  static const String userBoxKey = 'user_box';
  static const String complaintBoxKey = 'complaint_box';
  static const String syncQueueBoxKey = 'sync_queue_box';
  static const String settingsBoxKey = 'settings_box';
  
  // SLA Deadlines (in days)
  static const Map<String, int> slaDeadlines = {
    'water': 3,
    'sanitation': 3,
    'health': 2,
    'roads': 7,
    'electricity': 2,
    'agriculture': 5,
    'other': 5,
  };
  
  // Gamification Points
  static const int pointsSubmitComplaint = 10;
  static const int pointsVerifiedResolution = 25;
  static const int pointsAccurateVerification = 20;
  
  // Image Compression
  static const int maxImageSizeKB = 500;
  static const int imageQuality = 85;
  
  // Network
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000;
  
  // Pagination
  static const int complaintsPerPage = 20;
  
  // Village Health Index Thresholds
  static const int healthIndexCrisis = 40;
  static const int healthIndexAtRisk = 70;
}
