import 'package:flutter/material.dart';
import 'package:christone/config/theme/theme_extensions.dart';

extension BuildContextExtensions on BuildContext {
  // Theme
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  ChristOneColors get appColors => theme.extension<ChristOneColors>()!;

  // Media Query
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  EdgeInsets get viewPadding => mediaQuery.viewPadding;
  EdgeInsets get viewInsets => mediaQuery.viewInsets;
  double get bottomInset => viewInsets.bottom;
  Brightness get platformBrightness => mediaQuery.platformBrightness;
  bool get isDarkMode => platformBrightness == Brightness.dark;

  // Responsive breakpoints
  bool get isSmallScreen => screenWidth < 360;
  bool get isMediumScreen => screenWidth >= 360 && screenWidth < 414;
  bool get isLargeScreen => screenWidth >= 414;

  // Navigation
  NavigatorState get navigator => Navigator.of(this);
  bool get canPop => Navigator.of(this).canPop();

  // Snackbar
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Focus
  void unfocus() => FocusScope.of(this).unfocus();
}
