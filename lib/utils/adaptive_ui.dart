import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AdaptiveUI {
  // Responsive breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // Get device type
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return DeviceType.mobile;
    if (width < tabletBreakpoint) return DeviceType.tablet;
    return DeviceType.desktop;
  }

  // Adaptive spacing
  static double getSpacing(BuildContext context, {
    double mobile = 16,
    double tablet = 24,
    double desktop = 32,
  }) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.desktop:
        return desktop;
    }
  }

  // Adaptive font sizes
  static double getFontSize(BuildContext context, {
    double mobile = 16,
    double tablet = 18,
    double desktop = 20,
  }) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.desktop:
        return desktop;
    }
  }

  // Adaptive grid columns
  static int getGridColumns(BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
  }) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.desktop:
        return desktop;
    }
  }

  // Smart color adaptation based on brightness
  static Color getAdaptiveColor(BuildContext context, {
    required Color lightColor,
    required Color darkColor,
  }) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? darkColor : lightColor;
  }

  // Adaptive container decoration
  static BoxDecoration getAdaptiveDecoration(BuildContext context, {
    bool isDarkMode = false,
  }) {
    return BoxDecoration(
      gradient: isDarkMode 
        ? AppColors.cardGradientDark 
        : AppColors.cardGradientLight,
      borderRadius: BorderRadius.circular(getSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadowPurple,
          blurRadius: getSpacing(context, mobile: 8, tablet: 12, desktop: 16),
          offset: Offset(0, getSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
        ),
      ],
    );
  }
}

enum DeviceType { mobile, tablet, desktop }

// Performance optimization utilities
class PerformanceUtils {
  // Debounce function to prevent excessive calls
  static Timer? _debounceTimer;
  static void debounce(VoidCallback callback, Duration delay) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, callback);
  }

  // Throttle function to limit call frequency
  static DateTime? _lastExecution;
  static void throttle(VoidCallback callback, Duration interval) {
    final now = DateTime.now();
    if (_lastExecution == null || 
        now.difference(_lastExecution!) >= interval) {
      _lastExecution = now;
      callback();
    }
  }

  // Optimized image loading
  static Widget optimizedImage({
    required String imagePath,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: width?.round(),
      cacheHeight: height?.round(),
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.image_not_supported),
        );
      },
    );
  }

  // Memory-efficient list builder
  static Widget optimizedListView({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    ScrollController? controller,
    EdgeInsets? padding,
    ScrollPhysics? physics,
  }) {
    return ListView.builder(
      controller: controller,
      padding: padding,
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      cacheExtent: 500,
    );
  }
}


