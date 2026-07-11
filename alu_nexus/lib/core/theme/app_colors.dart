import 'package:flutter/material.dart';

/// ALU Nexus's brand colors — navy and red, taken from ALU's own site
/// (alueducation.com: heading/accent color #002E6D, button/CTA color
/// #D00D2D), not a generic placeholder palette. These don't change between
/// light and dark theme (a brand gradient reads fine on either), so they
/// stay plain static constants rather than living in [AppColorsExt] below.
class AppColors {
  AppColors._();

  static const Color gradientStart = Color(0xFF002E6D);
  static const Color gradientEnd = Color(0xFFD00D2D);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );
}

/// Everything else — surfaces, text, status/category colors — depends on
/// light vs dark theme, so it's a [ThemeExtension] rather than static
/// constants: fetch it via `context.colors` (e.g. `context.colors.textPrimary`),
/// and [AppTheme.light]/[AppTheme.dark] supply the matching instance.
@immutable
class AppColorsExt extends ThemeExtension<AppColorsExt> {
  const AppColorsExt({
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.statusAppliedBg,
    required this.statusAppliedText,
    required this.statusReviewBg,
    required this.statusReviewText,
    required this.statusAcceptedBg,
    required this.statusAcceptedText,
    required this.statusRejectedBg,
    required this.statusRejectedText,
    required this.categoryDesignBg,
    required this.categoryDesignIcon,
    required this.categoryEngineeringBg,
    required this.categoryEngineeringIcon,
    required this.categoryMarketingBg,
    required this.categoryMarketingIcon,
    required this.categoryDataBg,
    required this.categoryDataIcon,
    required this.categoryOtherBg,
    required this.categoryOtherIcon,
  });

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color surface;
  final Color surfaceMuted;
  final Color border;

  // Status colors — meaning-bearing, keep consistent across the app.
  final Color statusAppliedBg;
  final Color statusAppliedText;
  final Color statusReviewBg;
  final Color statusReviewText;
  final Color statusAcceptedBg;
  final Color statusAcceptedText;
  final Color statusRejectedBg;
  final Color statusRejectedText;

  // Category tile colors, matching the discovery screen mockup.
  final Color categoryDesignBg;
  final Color categoryDesignIcon;
  final Color categoryEngineeringBg;
  final Color categoryEngineeringIcon;
  final Color categoryMarketingBg;
  final Color categoryMarketingIcon;
  final Color categoryDataBg;
  final Color categoryDataIcon;
  final Color categoryOtherBg;
  final Color categoryOtherIcon;

  static const light = AppColorsExt(
    textPrimary: Color(0xFF1F1F1D),
    textSecondary: Color(0xFF6B6A65),
    textMuted: Color(0xFF9B9A94),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF4F3F0),
    border: Color(0xFFE3E1DA),
    statusAppliedBg: Color(0xFFF4F3F0),
    statusAppliedText: Color(0xFF6B6A65),
    statusReviewBg: Color(0xFFFAEEDA),
    statusReviewText: Color(0xFF854F0B),
    statusAcceptedBg: Color(0xFFEAF3DE),
    statusAcceptedText: Color(0xFF27500A),
    statusRejectedBg: Color(0xFFFCEBEB),
    statusRejectedText: Color(0xFFA32D2D),
    categoryDesignBg: Color(0xFFFBEAF0),
    categoryDesignIcon: Color(0xFF993556),
    categoryEngineeringBg: Color(0xFFEEEDFE),
    categoryEngineeringIcon: Color(0xFF534AB7),
    categoryMarketingBg: Color(0xFFEAF3DE),
    categoryMarketingIcon: Color(0xFF3B6D11),
    categoryDataBg: Color(0xFFFAEEDA),
    categoryDataIcon: Color(0xFF854F0B),
    categoryOtherBg: Color(0xFFF1EFE8),
    categoryOtherIcon: Color(0xFF5F5E5A),
  );

  static const dark = AppColorsExt(
    textPrimary: Color(0xFFF0EFED),
    textSecondary: Color(0xFFB4B2AB),
    textMuted: Color(0xFF8B897F),
    surface: Color(0xFF18181B),
    surfaceMuted: Color(0xFF27272A),
    border: Color(0xFF39393D),
    statusAppliedBg: Color(0xFF2C2C2F),
    statusAppliedText: Color(0xFFC7C5BF),
    statusReviewBg: Color(0xFF3D3016),
    statusReviewText: Color(0xFFE8B95D),
    statusAcceptedBg: Color(0xFF1E3312),
    statusAcceptedText: Color(0xFF93CB63),
    statusRejectedBg: Color(0xFF3A1D1D),
    statusRejectedText: Color(0xFFE98787),
    categoryDesignBg: Color(0xFF3A2530),
    categoryDesignIcon: Color(0xFFE39BB9),
    categoryEngineeringBg: Color(0xFF262445),
    categoryEngineeringIcon: Color(0xFFACA1F5),
    categoryMarketingBg: Color(0xFF213319),
    categoryMarketingIcon: Color(0xFF9BCB6B),
    categoryDataBg: Color(0xFF3D3018),
    categoryDataIcon: Color(0xFFE8B95D),
    categoryOtherBg: Color(0xFF2A2A28),
    categoryOtherIcon: Color(0xFFB0AEA8),
  );

  @override
  AppColorsExt copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? statusAppliedBg,
    Color? statusAppliedText,
    Color? statusReviewBg,
    Color? statusReviewText,
    Color? statusAcceptedBg,
    Color? statusAcceptedText,
    Color? statusRejectedBg,
    Color? statusRejectedText,
    Color? categoryDesignBg,
    Color? categoryDesignIcon,
    Color? categoryEngineeringBg,
    Color? categoryEngineeringIcon,
    Color? categoryMarketingBg,
    Color? categoryMarketingIcon,
    Color? categoryDataBg,
    Color? categoryDataIcon,
    Color? categoryOtherBg,
    Color? categoryOtherIcon,
  }) {
    return AppColorsExt(
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      statusAppliedBg: statusAppliedBg ?? this.statusAppliedBg,
      statusAppliedText: statusAppliedText ?? this.statusAppliedText,
      statusReviewBg: statusReviewBg ?? this.statusReviewBg,
      statusReviewText: statusReviewText ?? this.statusReviewText,
      statusAcceptedBg: statusAcceptedBg ?? this.statusAcceptedBg,
      statusAcceptedText: statusAcceptedText ?? this.statusAcceptedText,
      statusRejectedBg: statusRejectedBg ?? this.statusRejectedBg,
      statusRejectedText: statusRejectedText ?? this.statusRejectedText,
      categoryDesignBg: categoryDesignBg ?? this.categoryDesignBg,
      categoryDesignIcon: categoryDesignIcon ?? this.categoryDesignIcon,
      categoryEngineeringBg: categoryEngineeringBg ?? this.categoryEngineeringBg,
      categoryEngineeringIcon: categoryEngineeringIcon ?? this.categoryEngineeringIcon,
      categoryMarketingBg: categoryMarketingBg ?? this.categoryMarketingBg,
      categoryMarketingIcon: categoryMarketingIcon ?? this.categoryMarketingIcon,
      categoryDataBg: categoryDataBg ?? this.categoryDataBg,
      categoryDataIcon: categoryDataIcon ?? this.categoryDataIcon,
      categoryOtherBg: categoryOtherBg ?? this.categoryOtherBg,
      categoryOtherIcon: categoryOtherIcon ?? this.categoryOtherIcon,
    );
  }

  @override
  AppColorsExt lerp(ThemeExtension<AppColorsExt>? other, double t) {
    if (other is! AppColorsExt) return this;
    return AppColorsExt(
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      statusAppliedBg: Color.lerp(statusAppliedBg, other.statusAppliedBg, t)!,
      statusAppliedText: Color.lerp(statusAppliedText, other.statusAppliedText, t)!,
      statusReviewBg: Color.lerp(statusReviewBg, other.statusReviewBg, t)!,
      statusReviewText: Color.lerp(statusReviewText, other.statusReviewText, t)!,
      statusAcceptedBg: Color.lerp(statusAcceptedBg, other.statusAcceptedBg, t)!,
      statusAcceptedText: Color.lerp(statusAcceptedText, other.statusAcceptedText, t)!,
      statusRejectedBg: Color.lerp(statusRejectedBg, other.statusRejectedBg, t)!,
      statusRejectedText: Color.lerp(statusRejectedText, other.statusRejectedText, t)!,
      categoryDesignBg: Color.lerp(categoryDesignBg, other.categoryDesignBg, t)!,
      categoryDesignIcon: Color.lerp(categoryDesignIcon, other.categoryDesignIcon, t)!,
      categoryEngineeringBg: Color.lerp(categoryEngineeringBg, other.categoryEngineeringBg, t)!,
      categoryEngineeringIcon: Color.lerp(categoryEngineeringIcon, other.categoryEngineeringIcon, t)!,
      categoryMarketingBg: Color.lerp(categoryMarketingBg, other.categoryMarketingBg, t)!,
      categoryMarketingIcon: Color.lerp(categoryMarketingIcon, other.categoryMarketingIcon, t)!,
      categoryDataBg: Color.lerp(categoryDataBg, other.categoryDataBg, t)!,
      categoryDataIcon: Color.lerp(categoryDataIcon, other.categoryDataIcon, t)!,
      categoryOtherBg: Color.lerp(categoryOtherBg, other.categoryOtherBg, t)!,
      categoryOtherIcon: Color.lerp(categoryOtherIcon, other.categoryOtherIcon, t)!,
    );
  }
}

/// Convenience accessor: `context.colors.textPrimary` instead of
/// `Theme.of(context).extension<AppColorsExt>()!.textPrimary`.
extension AppColorsContext on BuildContext {
  AppColorsExt get colors => Theme.of(this).extension<AppColorsExt>()!;
}
