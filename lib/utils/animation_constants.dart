import 'package:flutter/animation.dart';

/// Gen Z-style animation constants with modern curves and timings
class AnimationConstants {
  // ===== DURATIONS =====
  static const Duration ultraFast = Duration(milliseconds: 150);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 700);
  static const Duration shimmer = Duration(milliseconds: 1500);

  // ===== GEN Z CURVES (Bouncy, Smooth, Organic) =====

  /// Bouncy entrance - perfect for cards and buttons
  static const Curve bounceIn = Curves.elasticOut;

  /// Smooth bounce - subtle spring effect
  static const Curve smoothBounce = Curves.easeOutBack;

  /// Quick bounce - fast spring for micro-interactions
  static const Curve quickBounce = Curves.easeOutCubic;

  /// Elastic - exaggerated bounce for emphasis
  static const Curve elastic = Curves.elasticInOut;

  /// Smooth ease - organic, natural motion
  static const Curve smoothEase = Curves.easeInOutCubic;

  /// Fast out slow in - material design standard
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;

  /// Decelerate - smooth slow down
  static const Curve decelerate = Curves.decelerate;

  /// Overshoot - goes past target then settles
  static const Curve overshoot = Curves.easeOutBack;

  /// Anticipate - pulls back before moving forward
  static const Curve anticipate = Curves.easeInBack;

  // ===== CUSTOM CUBIC CURVES =====

  /// Gen Z signature curve - smooth with slight bounce
  static const Curve genZSignature = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Liquid motion - fluid, organic movement
  static const Curve liquid = Cubic(0.25, 0.46, 0.45, 0.94);

  /// Snappy - quick and responsive
  static const Curve snappy = Cubic(0.4, 0.0, 0.2, 1.0);

  /// Smooth pop - subtle pop effect
  static const Curve smoothPop = Cubic(0.68, -0.55, 0.265, 1.55);

  // ===== SPRING PHYSICS PARAMETERS =====

  /// Standard spring - balanced bounce
  static const SpringDescription standardSpring = SpringDescription(
    mass: 1.0,
    stiffness: 180.0,
    damping: 12.0,
  );

  /// Bouncy spring - more pronounced bounce
  static const SpringDescription bouncySpring = SpringDescription(
    mass: 1.0,
    stiffness: 200.0,
    damping: 8.0,
  );

  /// Gentle spring - subtle, smooth
  static const SpringDescription gentleSpring = SpringDescription(
    mass: 1.0,
    stiffness: 150.0,
    damping: 15.0,
  );

  /// Stiff spring - quick, minimal bounce
  static const SpringDescription stiffSpring = SpringDescription(
    mass: 0.5,
    stiffness: 250.0,
    damping: 20.0,
  );

  // ===== SCALE VALUES =====
  static const double scalePressed = 0.95;
  static const double scaleHover = 1.02;
  static const double scaleActive = 1.05;
  static const double scaleNormal = 1.0;
  static const double scaleMicro = 0.98;

  // ===== STAGGER DELAYS =====
  static const Duration staggerShort = Duration(milliseconds: 50);
  static const Duration staggerMedium = Duration(milliseconds: 80);
  static const Duration staggerLong = Duration(milliseconds: 120);

  // ===== OPACITY VALUES =====
  static const double opacityHidden = 0.0;
  static const double opacityFaint = 0.3;
  static const double opacityMedium = 0.6;
  static const double opacityVisible = 1.0;

  // ===== SLIDE DISTANCES =====
  static const double slideShort = 20.0;
  static const double slideMedium = 40.0;
  static const double slideLong = 60.0;

  // ===== ROTATION VALUES (in radians) =====
  static const double rotationQuarter = 0.785398; // 45 degrees
  static const double rotationHalf = 1.5708; // 90 degrees
  static const double rotationFull = 6.28319; // 360 degrees
}
