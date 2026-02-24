// ============================================================
// SoApp Design Tokens — Single Source of Truth
// ============================================================
// 8px base grid. All spacing derives from multiples of 8.
// Import this file instead of hardcoding pixel values.
// ============================================================

import 'package:flutter/material.dart';

/// Spacing based on 8px grid
class Spacing {
  Spacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // Common EdgeInsets shortcuts
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets sectionGap = EdgeInsets.only(top: lg);
}

/// Border radii — premium rounded feel
class Radii {
  Radii._();

  static const double card = 20;
  static const double button = 16;
  static const double fab = 28;
  static const double sheet = 24;
  static const double input = 16;
  static const double badge = 10;

  // Pre-built BorderRadius constants
  static final BorderRadius cardRadius = BorderRadius.circular(card);
  static final BorderRadius buttonRadius = BorderRadius.circular(button);
  static final BorderRadius fabRadius = BorderRadius.circular(fab);
  static final BorderRadius sheetRadius = BorderRadius.circular(sheet);
  static final BorderRadius inputRadius = BorderRadius.circular(input);
}

/// Standardized component sizes
class ComponentSize {
  ComponentSize._();

  static const double buttonHeight = 52;
  static const double iconSmall = 20;
  static const double iconMedium = 24;
  static const double iconLarge = 28;
  static const double avatarSmall = 36;
  static const double avatarMedium = 48;
  static const double navBarHeight = 64;
  static const double fabSize = 64;
  static const double searchBarHeight = 48;
  static const double productCardAspectRatio = 0.72;
}
