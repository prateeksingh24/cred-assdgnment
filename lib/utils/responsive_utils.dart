import 'package:flutter/material.dart';

class ResponsiveUtils {
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static bool isMobile(BuildContext context) {
    return getScreenWidth(context) < 600;
  }

  static bool isTablet(BuildContext context) {
    return getScreenWidth(context) >= 600 && getScreenWidth(context) < 1024;
  }

  static bool isDesktop(BuildContext context) {
    return getScreenWidth(context) >= 1024;
  }

  
  static double getFontSize(BuildContext context, double baseSize) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 360) {
      return baseSize * 0.85;
    } else if (screenWidth < 600) {
      return baseSize;
    } else if (screenWidth < 1024) {
      return baseSize * 1.1;
    } else {
      return baseSize * 1.2;
    }
  }


  static double getPadding(BuildContext context, double basePadding) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 360) {
      return basePadding * 0.8;
    } else if (screenWidth < 600) {
      return basePadding;
    } else if (screenWidth < 1024) {
      return basePadding * 1.2;
    } else {
      return basePadding * 1.5;
    }
  }

  
  static double getSpacing(BuildContext context, double baseSpacing) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 360) {
      return baseSpacing * 0.8;
    } else if (screenWidth < 600) {
      return baseSpacing;
    } else if (screenWidth < 1024) {
      return baseSpacing * 1.15;
    } else {
      return baseSpacing * 1.3;
    }
  }

  static double getIconSize(BuildContext context, double baseSize) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 360) {
      return baseSize * 0.85;
    } else if (screenWidth < 600) {
      return baseSize;
    } else if (screenWidth < 1024) {
      return baseSize * 1.1;
    } else {
      return baseSize * 1.2;
    }
  }

  static double getBorderRadius(BuildContext context, double baseRadius) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 360) {
      return baseRadius * 0.9;
    } else if (screenWidth < 600) {
      return baseRadius;
    } else {
      return baseRadius * 1.1;
    }
  }

  
  static double getMaxCardWidth(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 600) {
      return screenWidth;
    } else if (screenWidth < 1024) {
      return 600;
    } else {
      return 700;
    }
  }

  
  static double getHorizontalMargin(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    final maxWidth = getMaxCardWidth(context);
    if (screenWidth > maxWidth) {
      return (screenWidth - maxWidth) / 2;
    }
    return 0;
  }


  static double getAspectRatio(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    if (screenWidth < 360) {
      return 1.5;
    } else if (screenWidth < 600) {
      return 1.6;
    } else if (screenWidth < 1024) {
      return 1.7;
    } else {
      return 1.8;
    }
  }
}
