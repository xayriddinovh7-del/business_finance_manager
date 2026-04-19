import 'package:flutter/material.dart';

abstract class AppColors {
  static const Color primary50  = Color(0xFFECFDF5);
  static const Color primary100 = Color(0xFFD1FAE5);
  static const Color primary200 = Color(0xFFA7F3D0);
  static const Color primary300 = Color(0xFF6EE7B7);
  static const Color primary400 = Color(0xFF34D399);
  static const Color primary500 = Color(0xFF10B981);
  static const Color primary600 = Color(0xFF059669);
  static const Color primary700 = Color(0xFF047857);
  static const Color primary800 = Color(0xFF065F46);
  static const Color primary900 = Color(0xFF064E3B);

  static const Color bgBase     = Color(0xFF0F172A); 
  static const Color bgSurface  = Color(0xFF1E293B); 
  static const Color bgElevated = Color(0xFF334155);
  static const Color bgOverlay  = Color(0xFF475569);

  static const Color textPrimary   = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textTertiary  = Color(0xFF64748B);
  static const Color textDisabled  = Color(0xFF475569);


  static const Color success     = Color(0xFF10B981);
  static const Color successBg   = Color(0xFF064E3B);
  static const Color warning     = Color(0xFFF59E0B);
  static const Color warningBg   = Color(0xFF451A03);
  static const Color danger      = Color(0xFFEF4444);
  static const Color dangerBg    = Color(0xFF450A0A);
  static const Color info        = Color(0xFF3B82F6);
  static const Color infoBg      = Color(0xFF1E3A5F);

  static const Color income      = Color(0xFF10B981);
  static const Color incomeBg    = Color(0xFF064E3B);
  static const Color expense     = Color(0xFFEF4444);
  static const Color expenseBg   = Color(0xFF450A0A);

  static const List<Color> chartPalette = [
    Color(0xFF10B981),
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF06B6D4),
    Color(0xFF84CC16),
    Color(0xFFA78BFA),
    Color(0xFFF97316),
  ];

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );

  static const LinearGradient incomeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF047857)],
  );

  static const LinearGradient expenseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
  );

  static const LinearGradient netPositiveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
  );
}
