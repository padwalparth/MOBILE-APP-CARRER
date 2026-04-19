import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds - Deep Obsidian
  static const Color background = Color(0xFF0A0A0A); 
  static const Color surface = Color(0xFF161616); 
  static const Color card = Color(0xFF1E1E1E); 
  
  // Primary & Accents - Cyber-Lime & Neon-Rose
  static const Color primary = Color(0xFFD4FF00); // IT-Lime / Cyber Lime
  static const Color secondary = Color(0xFFFF007A); // Neon Rose
  static const Color accent = Color(0xFF00F0FF); // Electric Cyan
  
  // Text - High Contrast
  static const Color textPrimary = Color(0xFFFFFFFF); 
  static const Color textSecondary = Color(0xFFB3B3B3); 
  static const Color textTertiary = Color(0xFF666666); 

  // Status
  static const Color success = Color(0xFF00FF94);
  static const Color error = Color(0xFFFF4D4D);
  static const Color warning = Color(0xFFFFB300);
  static const Color info = Color(0xFF00F0FF);
  
  // Glassmorphism - Premium Frosted
  static const Color glass = Color(0x1AFFFFFF); 
  static const Color glassBorder = Color(0x33FFFFFF); 

  // Light Theme Colors (Clean Pro)
  static const Color backgroundLight = Color(0xFFFFFFFF); 
  static const Color surfaceLight = Color(0xFFF5F5F7); 
  static const Color textPrimaryLight = Color(0xFF000000); 
  static const Color textSecondaryLight = Color(0xFF86868B); 
  static const Color cardLight = Color(0xFFFFFFFF); 

  // Gradients - Cyber Glow
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFFA6CC00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyberGradient = LinearGradient(
    colors: [secondary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
