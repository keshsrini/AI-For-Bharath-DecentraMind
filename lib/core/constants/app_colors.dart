import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2E7D32); // Green for rural/agriculture
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primaryLight = Color(0xFF66BB6A);
  
  // Status Colors
  static const Color pending = Color(0xFFFFA726); // Orange
  static const Color verified = Color(0xFF42A5F5); // Blue
  static const Color inProgress = Color(0xFF7E57C2); // Purple
  static const Color resolved = Color(0xFF66BB6A); // Green
  static const Color escalated = Color(0xFFEF5350); // Red
  static const Color disputed = Color(0xFFFF7043); // Deep Orange
  
  // Health Index Colors
  static const Color healthCrisis = Color(0xFFD32F2F); // Red
  static const Color healthAtRisk = Color(0xFFFFA000); // Amber
  static const Color healthHealthy = Color(0xFF388E3C); // Green
  
  // SLA Colors
  static const Color slaOnTime = Color(0xFF4CAF50);
  static const Color slaWarning = Color(0xFFFF9800);
  static const Color slaBreached = Color(0xFFF44336);
  
  // UI Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  
  // Role Colors
  static const Color citizenAccent = Color(0xFF2196F3);
  static const Color volunteerAccent = Color(0xFF9C27B0);
  static const Color officerAccent = Color(0xFFFF5722);
  static const Color adminAccent = Color(0xFF607D8B);
}
