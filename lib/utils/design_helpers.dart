import 'dart:ui';
import 'package:flutter/material.dart';
import 'colors.dart';

class DesignHelpers {
  /// Glassmorphic Container
  static Widget glassContainer({
    required Widget child,
    double blur = 10,
    double borderRadius = 16,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? color,
    BoxBorder? border,
  }) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: color ?? AppColors.glassBackground,
              borderRadius: BorderRadius.circular(borderRadius),
              border: border ??
                  Border.all(color: AppColors.glassBorder, width: 1.5),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  /// Neumorphic Container
  static Widget neumorphicContainer({
    required Widget child,
    double borderRadius = 16,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? color,
    double depth = 10,
  }) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.neumorphicBase,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.neumorphicShadowLight,
            offset: Offset(-depth / 2, -depth / 2),
            blurRadius: depth,
          ),
          BoxShadow(
            color: AppColors.neumorphicShadowDark,
            offset: Offset(depth / 2, depth / 2),
            blurRadius: depth,
          ),
        ],
      ),
      child: child,
    );
  }

  /// Holographic Gradient Decoration
  static BoxDecoration holographicDecoration({
    double borderRadius = 16,
    List<Color>? colors,
    double opacity = 0.8,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: LinearGradient(
        colors: (colors ?? AppColors.holoGradient)
            .map((c) => c.withOpacity(opacity))
            .toList(),
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: (colors ?? AppColors.holoGradient).first.withOpacity(0.3),
          blurRadius: 15,
          spreadRadius: 2,
        ),
      ],
    );
  }

  /// Holographic Border Wrapper
  static Widget holoBorder({
    required Widget child,
    double borderRadius = 16,
    double borderWidth = 2,
    List<Color>? colors,
  }) {
    return Container(
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          colors: colors ?? AppColors.holoGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius - borderWidth),
          color: Colors.white,
        ),
        child: child,
      ),
    );
  }
}
