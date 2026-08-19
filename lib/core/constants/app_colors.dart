import 'package:flutter/material.dart';

/// CareBridge Color System - Premium Healthcare Palette
class AppColors {
  // Brand Primary & Accents
  static const Color primary = Color(0xFF0D9488); // Soothing Teal
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFF14B8A6);
  static const Color primaryContainer = Color(0xFFCCFBF1);
  static const Color onPrimaryContainer = Color(0xFF115E59);

  static const Color secondary = Color(0xFF2563EB); // Royal Clinical Blue
  static const Color secondaryLight = Color(0xFF3B82F6);
  static const Color secondaryContainer = Color(0xFFDBEAFE);
  static const Color onSecondaryContainer = Color(0xFF1E40AF);

  static const Color accent = Color(0xFF10B981); // Health Emerald / Mint
  static const Color accentContainer = Color(0xFFD1FAE5);

  // Status & Medical Triage Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerContainer = Color(0xFFFEE2E2);
  static const Color emergencyRed = Color(0xFFDC2626);
  static const Color emergencyBg = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0284C7);
  static const Color infoContainer = Color(0xFFE0F2FE);

  // Light Theme Surfaces
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // Dark Theme Surfaces
  static const Color bgDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF151E32);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  // Symptom Severity Gradient Colors (1-10 scale)
  static Color getSeverityColor(int severity) {
    if (severity <= 3) return const Color(0xFF10B981); // Mild - Emerald
    if (severity <= 6) return const Color(0xFFF59E0B); // Moderate - Amber
    if (severity <= 8) return const Color(0xFFF97316); // High - Orange
    return const Color(0xFFEF4444); // Severe - Crimson
  }

  static String getSeverityLabel(int severity) {
    if (severity <= 2) return 'Mild ($severity/10)';
    if (severity <= 4) return 'Low-Moderate ($severity/10)';
    if (severity <= 6) return 'Moderate ($severity/10)';
    if (severity <= 8) return 'Significant ($severity/10)';
    return 'Severe ($severity/10)';
  }
}
