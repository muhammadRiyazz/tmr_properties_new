import 'package:flutter/material.dart';

class AppColors {
  // Brand Executive Luxury Palette
  static const Color primary = Color(0xFF0B132B); // Midnight Sapphire
  static const Color primaryDark = Color(0xFF060A17);
  static const Color primaryLight = Color(0xFF1C2541);
  static const Color surfaceElevated = Color(0xFF1E293B);

  // Accents & Luxury Highlights
  static const Color accent = Color(0xFF2563EB); // Royal Blue
  static const Color accentLight = Color(0xFFEFF6FF);
  static const Color gold = Color(0xFFD97706); // Luxury Amber Gold
  static const Color goldLight = Color(0xFFFEF3C7);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFF3E8FF);

  // Status & Semantic Colors
  static const Color success = Color(0xFF10B981); // Emerald Green
  static const Color successLight = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color danger = Color(0xFFEF4444); // Crimson / Coral Red
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0284C7); // Sky Blue
  static const Color infoLight = Color(0xFFF0F9FF);

  // Neutrals & Surfaces
  static const Color background = Color(0xFFF8FAFC); // Clean Slate
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF1F5F9);
  static const Color surfaceMuted = Color(0xFFF8FAFC);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color borderFocus = Color(0xFF3B82F6);

  // Typography
  static const Color textPrimary = Color(0xFF0F172A); // High contrast dark slate
  static const Color textSecondary = Color(0xFF64748B); // Slate neutral
  static const Color textTertiary = Color(0xFF94A3B8); // Muted neutral
  static const Color textInverse = Color(0xFFFFFFFF);

  // WhatsApp & Chat
  static const Color whatsappGreen = Color(0xFF25D366);
  static const Color whatsappDark = Color(0xFF075E54);
  static const Color whatsappChatBg = Color(0xFFEFEAE2);
  static const Color whatsappBubbleSelf = Color(0xFFDCF8C6);

  // Shimmer Effect
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF8FAFC);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0B132B), Color(0xFF1E293B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status Color Mapping
  static Color getStatusColor(dynamic statusId) {
    final id = statusId?.toString();
    switch (id) {
      case '1': // Pending
        return warning;
      case '2': // Assigned
        return accent;
      case '49': // Interested
        return success;
      case '53': // Will Inform
        return info;
      case '55': // Registration completed
        return purple;
      case '20': // Not Interested
        return danger;
      default:
        return textSecondary;
    }
  }

  static Color getStatusBgColor(dynamic statusId) {
    final id = statusId?.toString();
    switch (id) {
      case '1':
        return warningLight;
      case '2':
        return accentLight;
      case '49':
        return successLight;
      case '53':
        return infoLight;
      case '55':
        return purpleLight;
      case '20':
        return dangerLight;
      default:
        return surfaceSecondary;
    }
  }
}
