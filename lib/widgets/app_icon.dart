import 'package:flutter/material.dart';

class AppIcon extends StatelessWidget {
  final double size;
  final bool showShadow;

  const AppIcon({
    super.key,
    this.size = 60,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.23),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.23),
        child: Image.asset(
          'assets/icons/app_icon.jpeg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to a simple icon if image fails to load
            return Container(
              color: Colors.white,
              child: Icon(
                Icons.check_circle,
                size: size * 0.6,
                color: Colors.blue,
              ),
            );
          },
        ),
      ),
    );
  }
}

