import 'package:flutter/material.dart';

/// NeuraAI — Green-Primary Design System (matching UI reference images)
abstract class AppColors {
  // ── Primary Green (matches screen1.png, rewards.png, ai_cimt.png) ──
  static const Color primary = Color(0xFF16A34A);        // Rich Emerald Green
  static const Color primaryLight = Color(0xFFDCFCE7);   // Soft Green Tint
  static const Color primaryMid = Color(0xFF22C55E);     // Medium Green
  static const Color primaryDark = Color(0xFF15803D);    // Deep Forest Green

  // ── Secondary: Blue accent for AI-CIMT and info ──
  static const Color secondary = Color(0xFF3B82F6);      // Sky Blue (AI-CIMT charts)
  static const Color secondaryLight = Color(0xFFEFF6FF); // Soft Blue Tint
  static const Color indigo = Color(0xFF6366F1);         // Indigo (badge colors)

  // ── Accent: Amber/Gold for streak & XP ──
  static const Color accent = Color(0xFFF59E0B);         // Warm Gold / Streak Amber
  static const Color accentLight = Color(0xFFFFFBEB);    // Soft Amber Tint
  static const Color accentDark = Color(0xFFD97706);     // Deep Amber

  // ── Alert / Rose ──
  static const Color rose = Color(0xFFEF4444);           // Alert Red
  static const Color roseLight = Color(0xFFFEF2F2);      // Soft Red Tint

  // ── Orange for medium difficulty ──
  static const Color orange = Color(0xFFF97316);
  static const Color orangeLight = Color(0xFFFFF7ED);

  // ── Purple for rewards ──
  static const Color purple = Color(0xFF8B5CF6);
  static const Color purpleLight = Color(0xFFF5F3FF);

  // ── Backgrounds & Surfaces ──
  static const Color background = Color(0xFFF8FAFC);     // Off-White Light Slate
  static const Color backgroundSecondary = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);        // White Card Surface
  static const Color surfaceLight = Color(0xFFF1F5F9);   // Subtle Grey
  static const Color surfaceGreen = Color(0xFFF0FDF4);   // Very light green surface

  // ── Typography ──
  static const Color textPrimary = Color(0xFF0F172A);    // Deep Slate
  static const Color textSecondary = Color(0xFF64748B);  // Muted Slate
  static const Color textMuted = Color(0xFF94A3B8);      // Light Slate
  static const Color textGreen = Color(0xFF15803D);      // Dark green text
  static const Color textBlue = Color(0xFF1D4ED8);       // Dark blue text

  // ── Feedback & Status ──
  static const Color success = Color(0xFF16A34A);        // Green (same as primary)
  static const Color warning = Color(0xFFF59E0B);        // Amber
  static const Color error = Color(0xFFEF4444);          // Red
  static const Color info = Color(0xFF3B82F6);           // Blue

  // ── Borders & Shadows ──
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color shadow = Color(0x0A0F172A);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF22C55E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenBlueGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF0EA5E9)],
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

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Legacy aliases (keep so existing code doesn't break)
  static const Color primaryLegacyBlue = Color(0xFF2563EB);
  static const Color secondaryGreen = Color(0xFF10B981);
  static const Color secondaryLightGreen = Color(0xFFECFDF5);
}