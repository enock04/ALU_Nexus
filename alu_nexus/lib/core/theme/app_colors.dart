import 'package:flutter/material.dart';

/// Central color palette for ALU Nexus.
///
/// Kept as named constants (rather than scattered hex literals) so the whole
/// app can be re-themed from one place — matches the reference mockups in
/// docs/ALU_Nexus_UI_Mockups.html.
class AppColors {
  AppColors._();

  static const Color gradientStart = Color(0xFF7F77DD);
  static const Color gradientEnd = Color(0xFFD4537E);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  static const Color textPrimary = Color(0xFF1F1F1D);
  static const Color textSecondary = Color(0xFF6B6A65);
  static const Color textMuted = Color(0xFF9B9A94);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF4F3F0);
  static const Color border = Color(0xFFE3E1DA);

  // Status colors — meaning-bearing, keep consistent across the app.
  static const Color statusAppliedBg = Color(0xFFF4F3F0);
  static const Color statusAppliedText = Color(0xFF6B6A65);
  static const Color statusReviewBg = Color(0xFFFAEEDA);
  static const Color statusReviewText = Color(0xFF854F0B);
  static const Color statusAcceptedBg = Color(0xFFEAF3DE);
  static const Color statusAcceptedText = Color(0xFF27500A);
  static const Color statusRejectedBg = Color(0xFFFCEBEB);
  static const Color statusRejectedText = Color(0xFFA32D2D);

  // Category tile colors, matching the discovery screen mockup.
  static const Color categoryDesignBg = Color(0xFFFBEAF0);
  static const Color categoryDesignIcon = Color(0xFF993556);
  static const Color categoryEngineeringBg = Color(0xFFEEEDFE);
  static const Color categoryEngineeringIcon = Color(0xFF534AB7);
  static const Color categoryMarketingBg = Color(0xFFEAF3DE);
  static const Color categoryMarketingIcon = Color(0xFF3B6D11);
  static const Color categoryDataBg = Color(0xFFFAEEDA);
  static const Color categoryDataIcon = Color(0xFF854F0B);
  static const Color categoryOtherBg = Color(0xFFF1EFE8);
  static const Color categoryOtherIcon = Color(0xFF5F5E5A);
}
