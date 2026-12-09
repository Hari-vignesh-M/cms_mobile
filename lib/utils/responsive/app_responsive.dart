import 'package:flutter/material.dart';

enum ScreenType { mobile, tablet, desktop }

/// Width based breakpoints used by every Meta Lead screen.
class AppResponsive {
  AppResponsive._();

  static const double mobileMax = 700;
  static const double tabletMax = 1100;

  static ScreenType typeOfWidth(double width) {
    if (width < mobileMax) return ScreenType.mobile;
    if (width < tabletMax) return ScreenType.tablet;
    return ScreenType.desktop;
  }

  static ScreenType of(BuildContext context) =>
      typeOfWidth(MediaQuery.sizeOf(context).width);

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenType.mobile;
  static bool isTablet(BuildContext context) =>
      of(context) == ScreenType.tablet;
  static bool isDesktop(BuildContext context) =>
      of(context) == ScreenType.desktop;

  /// Picks a value for the current screen size.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    required T desktop,
  }) {
    switch (of(context)) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet ?? desktop;
      case ScreenType.desktop:
        return desktop;
    }
  }

  /// Page gutter that grows with the screen.
  static double pagePadding(BuildContext context) =>
      value(context, mobile: 12.0, tablet: 20.0, desktop: 28.0);
}
