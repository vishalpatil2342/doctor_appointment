import 'dart:ui';
import 'package:flutter/material.dart';

class AdaptiveGlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;

  const AdaptiveGlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    // Detect if the app is currently in Dark Mode
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Adjust opacity based on theme: 
    // Dark mode uses white frost, Light mode uses dark/grey frost
    final frostColor = isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05);
    final borderColor = isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1);

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: padding ?? const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: frostColor,
            borderRadius: borderRadius ?? BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}