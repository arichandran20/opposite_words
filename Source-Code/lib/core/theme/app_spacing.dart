import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';

/// Shared spacing, corner radii, shadows, and responsive layout helpers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusXl = 24;

  static const BorderRadius borderRadiusSm =
      BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius borderRadiusMd =
      BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius borderRadiusLg =
      BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius borderRadiusXl =
      BorderRadius.all(Radius.circular(radiusXl));

  static const double maxContentWidth = 720;

  /// Subtle elevation shadow for white cards on light surfaces.
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: AppColors.shadowPurple,
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: AppColors.shadowBlue,
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  /// Stronger shadow reserved for featured purple-blue hero cards.
  static const List<BoxShadow> heroShadow = [
    BoxShadow(
      color: Color(0x284C1D95),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  /// Adaptive horizontal padding across compact phones, standard phones, and tablets.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 600) {
      return xxl;
    }
    if (width < 360) {
      return md;
    }
    return lg;
  }

  /// Responsive screen padding respecting width breakpoints.
  static EdgeInsets screenPadding(BuildContext context) {
    final horizontal = horizontalPadding(context);
    return EdgeInsets.fromLTRB(horizontal, lg, horizontal, xxl);
  }
}
