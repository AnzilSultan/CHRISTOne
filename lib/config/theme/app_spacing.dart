import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double jumbo = 48;
  static const double mega = 64;

  // Common EdgeInsets
  static const EdgeInsets paddingAllSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingAllMd = EdgeInsets.all(md);
  static const EdgeInsets paddingAllLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingAllXl = EdgeInsets.all(xl);
  static const EdgeInsets paddingAllXxl = EdgeInsets.all(xxl);
  static const EdgeInsets paddingHorizontalLg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets paddingHorizontalXl = EdgeInsets.symmetric(horizontal: xl);
  static const EdgeInsets paddingHorizontalXxl = EdgeInsets.symmetric(horizontal: xxl);
  static const EdgeInsets paddingHorizontalMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: xl, vertical: lg);

  // Legacy aliases
  static const double tiny = xs;
  static const double small = sm;
  static const double normal = md;
  static const double large = lg;
  static const EdgeInsets edgeInsetsAllNormal = paddingAllMd;
  static const EdgeInsets edgeInsetsHNormal = paddingHorizontalMd;

  static const SizedBox gapSmall = SizedBox(height: sm, width: sm);
  static const SizedBox gapNormal = SizedBox(height: md, width: md);
  static const SizedBox gapLarge = SizedBox(height: lg, width: lg);
}
