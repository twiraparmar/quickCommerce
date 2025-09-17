
import 'package:flutter/material.dart';

class Responsive {

  static double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  static double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;
  static double statusBarHeight(BuildContext context) => MediaQuery.of(context).padding.top;
  static double bottomBarHeight(BuildContext context) => MediaQuery.of(context).padding.bottom;
  static bool isSmall(BuildContext context) =>
      MediaQuery.of(context).size.width < 400;

  static bool isMedium(BuildContext context) =>
      MediaQuery.of(context).size.width >= 400 &&
          MediaQuery.of(context).size.width < 700;

  static bool isLarge(BuildContext context) =>
      MediaQuery.of(context).size.width >= 700;
  // Percentage-based dimensions
  static double widthPercentage(BuildContext context, double percentage) {
    return screenWidth(context) * (percentage / 100);
  }

  static double heightPercentage(BuildContext context, double percentage) {
    return screenHeight(context) * (percentage / 100);
  }

  // Responsive font sizing
  static double fontSize(BuildContext context, double size) {
    double scaleFactor = screenWidth(context) / 375; // 375 is typical mobile width
    return size * scaleFactor;
  }

  // Standard padding sets
  static EdgeInsets screenPadding(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: widthPercentage(context, 5),
      vertical: heightPercentage(context, 2),
    );
  }

  static EdgeInsets contentPadding(BuildContext context) {
    return EdgeInsets.all(widthPercentage(context, 4));
  }

  static EdgeInsets cardPadding(BuildContext context) {
    return EdgeInsets.all(widthPercentage(context, 3));
  }

  static EdgeInsets smallPadding(BuildContext context) {
    return EdgeInsets.all(widthPercentage(context, 2));
  }

  static EdgeInsets tinyPadding(BuildContext context) {
    return EdgeInsets.all(widthPercentage(context, 1));
  }

  // Directional padding
  static EdgeInsets horizontalPadding(BuildContext context, [double percentage = 5]) {
    return EdgeInsets.symmetric(
      horizontal: widthPercentage(context, percentage),
    );
  }

  static EdgeInsets verticalPadding(BuildContext context, [double percentage = 2]) {
    return EdgeInsets.symmetric(
      vertical: heightPercentage(context, percentage),
    );
  }

  // Button padding
  static EdgeInsets buttonPadding(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: widthPercentage(context, 6),
      vertical: heightPercentage(context, 1.5),
    );
  }

  // Margin sets
  static EdgeInsets screenMargin(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: widthPercentage(context, 4),
    );
  }

  static EdgeInsets sectionMargin(BuildContext context) {
    return EdgeInsets.only(
      bottom: heightPercentage(context, 3),
    );
  }

  // Responsive border radius
  static double borderRadius(BuildContext context) {
    return widthPercentage(context, 2);
  }

  // Device type detection
  static bool isMobile(BuildContext context) => screenWidth(context) < 600;
  static bool isTablet(BuildContext context) => screenWidth(context) >= 600 && screenWidth(context) < 1024;
  static bool isDesktop(BuildContext context) => screenWidth(context) >= 1024;
}