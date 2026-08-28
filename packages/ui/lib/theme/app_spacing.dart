import 'package:flutter/material.dart';

/// Design tokens for consistent spacing, touch targets, and layout across the platform.
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  // Touch targets minimum size for WCAG 2.1 accessibility
  static const double minTouchTarget = 48.0;
}

/// Standardized border radii for consistent corner rounding.
class AppRadii {
  static const BorderRadius sm = BorderRadius.all(Radius.circular(4.0));
  static const BorderRadius md = BorderRadius.all(Radius.circular(8.0));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(12.0));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(16.0));
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(24.0));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999.0));
}

/// Standardized elevation shadows.
class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F000000),
      offset: Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> modal = [
    BoxShadow(
      color: Color(0x29000000),
      offset: Offset(0, 10),
      blurRadius: 30,
      spreadRadius: 0,
    ),
  ];
}
