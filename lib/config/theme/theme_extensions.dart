import 'package:christone/config/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Semantic colours that Material's ColorScheme does not model.
class ChristOneColors extends ThemeExtension<ChristOneColors> {
  final Color income;
  final Color expense;
  final Color savings;
  final Color warning;
  final Color info;
  final Color success;
  final List<Color> chartPalette;
  final Color cardGradientStart;
  final Color cardGradientEnd;

  const ChristOneColors({
    required this.income,
    required this.expense,
    required this.savings,
    required this.warning,
    required this.info,
    required this.success,
    required this.chartPalette,
    required this.cardGradientStart,
    required this.cardGradientEnd,
  });

  factory ChristOneColors.light() {
    return const ChristOneColors(
      income: AppColors.income,
      expense: AppColors.expense,
      savings: AppColors.savings,
      warning: AppColors.warning,
      info: AppColors.info,
      success: AppColors.success,
      chartPalette: AppColors.chartPalette,
      cardGradientStart: AppColors.primary,
      cardGradientEnd: AppColors.primaryContainer,
    );
  }

  factory ChristOneColors.dark() {
    return const ChristOneColors(
      income: AppColors.incomeDark,
      expense: AppColors.expenseDark,
      savings: AppColors.savingsDark,
      warning: AppColors.warningDark,
      info: AppColors.infoDark,
      success: AppColors.successDark,
      chartPalette: AppColors.chartPaletteDark,
      cardGradientStart: AppColors.primaryContainer,
      cardGradientEnd: AppColors.primaryContainerDark,
    );
  }

  LinearGradient get cardGradient => LinearGradient(
        colors: [cardGradientStart, cardGradientEnd],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  @override
  ThemeExtension<ChristOneColors> copyWith({
    Color? income,
    Color? expense,
    Color? savings,
    Color? warning,
    Color? info,
    Color? success,
    List<Color>? chartPalette,
    Color? cardGradientStart,
    Color? cardGradientEnd,
  }) {
    return ChristOneColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      savings: savings ?? this.savings,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      success: success ?? this.success,
      chartPalette: chartPalette ?? this.chartPalette,
      cardGradientStart: cardGradientStart ?? this.cardGradientStart,
      cardGradientEnd: cardGradientEnd ?? this.cardGradientEnd,
    );
  }

  @override
  ThemeExtension<ChristOneColors> lerp(
    covariant ThemeExtension<ChristOneColors>? other,
    double t,
  ) {
    if (other is! ChristOneColors) {
      return this;
    }
    return ChristOneColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      savings: Color.lerp(savings, other.savings, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      success: Color.lerp(success, other.success, t)!,
      chartPalette: t < 0.5 ? chartPalette : other.chartPalette,
      cardGradientStart: Color.lerp(cardGradientStart, other.cardGradientStart, t)!,
      cardGradientEnd: Color.lerp(cardGradientEnd, other.cardGradientEnd, t)!,
    );
  }
}
