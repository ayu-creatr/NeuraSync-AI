import 'package:flutter/material.dart';

/// NeuraAI Clean, Crisp Medical Light Theme Color Tokens
abstract class AppColors {
  // Brand & Accent Colors
  static const Color primary = Color(0xFF2563EB);       // Modern Royal Medical Blue
  static const Color primaryLight = Color(0xFFEFF6FF);  // Soft Blue Tint
  static const Color indigo = Color(0xFF4F46E5);        // Clean Indigo
  static const Color secondary = Color(0xFF10B981);     // Fresh Recovery Emerald
  static const Color secondaryLight = Color(0xFFECFDF5);// Soft Emerald Tint
  static const Color accent = Color(0xFFF59E0B);        // Warm Gold / Streak Amber
  static const Color accentLight = Color(0xFFFFFBEB);   // Soft Amber Tint
  static const Color rose = Color(0xFFEF4444);          // Coral Red for Alerts
  static const Color roseLight = Color(0xFFFEF2F2);     // Soft Red Tint

  // Clean Crisp Light Backgrounds & Surfaces
  static const Color background = Color(0xFFF8FAFC);    // Crisp Off-White / Pure Light Slate
  static const Color backgroundSecondary = Color(0xFFFFFFFF); // Pure White
  static const Color surface = Color(0xFFFFFFFF);       // Crisp White Card
  static const Color surfaceLight = Color(0xFFF1F5F9);  // Subtle Elevated Grey

  // Typography
  static const Color textPrimary = Color(0xFF0F172A);   // Deep Slate Black for High Contrast
  static const Color textSecondary = Color(0xFF64748B); // Refined Muted Slate
  static const Color textMuted = Color(0xFF94A3B8);     // Light Slate

  // Feedback & Status
  static const Color success = Color(0xFF10B981);       // Emerald Green
  static const Color warning = Color(0xFFF59E0B);       // Amber
  static const Color error = Color(0xFFEF4444);         // Red
  static const Color info = Color(0xFF0EA5E9);          // Sky Blue

  // Borders & Shadows
  static const Color border = Color(0xFFE2E8F0);        // Subtle Clean Border
  static const Color borderLight = Color(0xFFF1F5F9);   // Ultra Soft Divider
  static const Color shadow = Color(0x0A0F172A);        // Soft Premium Shadow

  // Gradients for Highlights (Clean & Vibrant)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}