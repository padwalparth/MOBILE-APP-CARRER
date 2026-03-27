import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF050511); // Deep Space
  static const Color surface = Color(0xFF0A0A1A); // Dark Void
  static const Color card = Color(0xFF13132B); // Nebula Card

  // Primary & Accents
  static const Color primary = Color(0xFF7B2CBF); // Neon Violet
  static const Color secondary = Color(0xFF00F0FF); // Electric Cyan
  static const Color accent = Color(0xFFFF007A); // Laser Magenta

  // Neons
  static const Color neonCyan = Color(0xFF00FFFF); 
  static const Color neonPink = Color(0xFFFF00A0); 
  static const Color neonGreen = Color(0xFF00E676); 
  static const Color neonGold = Color(0xFFFFD700); 
  static const Color neonPurple = Color(0xFF9D4EDD); 

  // Text
  static const Color textPrimary = Color(0xFFF8FAFC); 
  static const Color textSecondary = Color(0xFFA0AABF); 
  static const Color textTertiary = Color(0xFF717C99); 

  // Status
  static const Color success = Color(0xFF00E676);
  static const Color error = Color(0xFFFF3366);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF00B4D8);
  
  // Glassmorphism
  static const Color glass = Color(0x3313132B); // 20% opacity card
  static const Color glassBorder = Color(0x1AFFFFFF); // 10% opacity white

  // Light Theme Colors
  static const Color backgroundLight = Color(0xFFF8FAFF); 
  static const Color surfaceLight = Color(0xFFFFFFFF); 
  static const Color textPrimaryLight = Color(0xFF0A0F2C); 
  static const Color textSecondaryLight = Color(0xFF64748B); 
  static const Color cardLight = Color(0xFFFFFFFF); 

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: const [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: const [secondary, primary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
