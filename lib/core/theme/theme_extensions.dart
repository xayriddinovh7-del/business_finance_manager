import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class AppSurfaceTheme extends ThemeExtension<AppSurfaceTheme> {
  const AppSurfaceTheme({
    required this.bgBase,
    required this.bgSurface,
    required this.bgElevated,
    required this.bgOverlay,
    required this.borderSubtle,
    required this.borderDefault,
  });

  final Color bgBase;
  final Color bgSurface;
  final Color bgElevated;
  final Color bgOverlay;
  final Color borderSubtle;
  final Color borderDefault;

  @override
  AppSurfaceTheme copyWith({
    Color? bgBase,
    Color? bgSurface,
    Color? bgElevated,
    Color? bgOverlay,
    Color? borderSubtle,
    Color? borderDefault,
  }) {
    return AppSurfaceTheme(
      bgBase: bgBase ?? this.bgBase,
      bgSurface: bgSurface ?? this.bgSurface,
      bgElevated: bgElevated ?? this.bgElevated,
      bgOverlay: bgOverlay ?? this.bgOverlay,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderDefault: borderDefault ?? this.borderDefault,
    );
  }

  @override
  AppSurfaceTheme lerp(AppSurfaceTheme? other, double t) {
    if (other is! AppSurfaceTheme) return this;
    return AppSurfaceTheme(
      bgBase: Color.lerp(bgBase, other.bgBase, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      bgOverlay: Color.lerp(bgOverlay, other.bgOverlay, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
    );
  }

  static const dark = AppSurfaceTheme(
    bgBase: AppColors.bgBase,
    bgSurface: AppColors.bgSurface,
    bgElevated: AppColors.bgElevated,
    bgOverlay: AppColors.bgOverlay,
    borderSubtle: Color(0xFF1E293B),
    borderDefault: Color(0xFF334155),
  );
}

@immutable
class AppFinanceTheme extends ThemeExtension<AppFinanceTheme> {
  const AppFinanceTheme({
    required this.income,
    required this.incomeBg,
    required this.expense,
    required this.expenseBg,
    required this.net,
    required this.netBg,
  });

  final Color income;
  final Color incomeBg;
  final Color expense;
  final Color expenseBg;
  final Color net;
  final Color netBg;

  @override
  AppFinanceTheme copyWith({
    Color? income, Color? incomeBg,
    Color? expense, Color? expenseBg,
    Color? net, Color? netBg,
  }) {
    return AppFinanceTheme(
      income: income ?? this.income,
      incomeBg: incomeBg ?? this.incomeBg,
      expense: expense ?? this.expense,
      expenseBg: expenseBg ?? this.expenseBg,
      net: net ?? this.net,
      netBg: netBg ?? this.netBg,
    );
  }

  @override
  AppFinanceTheme lerp(AppFinanceTheme? other, double t) {
    if (other is! AppFinanceTheme) return this;
    return AppFinanceTheme(
      income: Color.lerp(income, other.income, t)!,
      incomeBg: Color.lerp(incomeBg, other.incomeBg, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseBg: Color.lerp(expenseBg, other.expenseBg, t)!,
      net: Color.lerp(net, other.net, t)!,
      netBg: Color.lerp(netBg, other.netBg, t)!,
    );
  }

  static const standard = AppFinanceTheme(
    income: AppColors.income,
    incomeBg: AppColors.incomeBg,
    expense: AppColors.expense,
    expenseBg: AppColors.expenseBg,
    net: AppColors.info,
    netBg: AppColors.infoBg,
  );
}
