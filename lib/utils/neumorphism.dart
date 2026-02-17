import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class Neumorphism {
  // Neumorphic container with soft shadows
  static BoxDecoration container({
    required BuildContext context,
    double borderRadius = 16,
    bool isPressed = false,
    bool isDarkMode = false,
  }) {
    final backgroundColor = isDarkMode ? AppColors.darkCard : AppColors.lightCard;
    final shadowColor = isDarkMode ? Colors.black : Colors.grey.shade300;
    final highlightColor = isDarkMode ? Colors.white10 : Colors.white;

    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: isPressed
          ? [
              // Inset shadow effect when pressed
                             BoxShadow(
                 color: shadowColor.withValues(alpha: 0.2),
                 offset: const Offset(2, 2),
                 blurRadius: 4,
               ),
            ]
          : [
              // Elevated shadow effect
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.15),
                offset: const Offset(8, 8),
                blurRadius: 16,
              ),
              BoxShadow(
                color: highlightColor.withValues(alpha: 0.7),
                offset: const Offset(-4, -4),
                blurRadius: 8,
              ),
            ],
    );
  }

  // Neumorphic button
  static Widget button({
    required Widget child,
    required VoidCallback onPressed,
    required BuildContext context,
    double borderRadius = 12,
    EdgeInsets padding = const EdgeInsets.all(16),
    bool isDarkMode = false,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;

        return GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) => setState(() => isPressed = false),
          onTapCancel: () => setState(() => isPressed = false),
          onTap: onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: padding,
            decoration: container(
              context: context,
              borderRadius: borderRadius,
              isPressed: isPressed,
              isDarkMode: isDarkMode,
            ),
            child: child,
          ),
        );
      },
    );
  }

  // Neumorphic card
  static Widget card({
    required Widget child,
    required BuildContext context,
    double borderRadius = 20,
    EdgeInsets padding = const EdgeInsets.all(20),
    bool isDarkMode = false,
    VoidCallback? onTap,
  }) {
    if (onTap == null) {
      return Container(
        padding: padding,
        decoration: container(
          context: context,
          borderRadius: borderRadius,
          isDarkMode: isDarkMode,
        ),
        child: child,
      );
    }

    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;

        return GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) => setState(() => isPressed = false),
          onTapCancel: () => setState(() => isPressed = false),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: padding,
            decoration: container(
              context: context,
              borderRadius: borderRadius,
              isPressed: isPressed,
              isDarkMode: isDarkMode,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

// Micro-interaction utilities
class MicroInteractions {
  // Subtle bounce animation
  static Widget bounceOnTap({
    required Widget child,
    required VoidCallback onTap,
    double scale = 0.95,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;

        return GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) {
            setState(() => isPressed = false);
            onTap();
          },
          onTapCancel: () => setState(() => isPressed = false),
          child: AnimatedScale(
            scale: isPressed ? scale : 1.0, // ignore: dead_code
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeInOut,
            child: child,
          ),
        );
      },
    );
  }

  // Ripple effect with color change
  static Widget rippleEffect({
    required Widget child,
    required VoidCallback onTap,
    Color rippleColor = Colors.blue,
    double borderRadius = 12,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: rippleColor.withValues(alpha: 0.1),
        highlightColor: rippleColor.withValues(alpha: 0.05),
        child: child,
      ),
    );
  }
}
